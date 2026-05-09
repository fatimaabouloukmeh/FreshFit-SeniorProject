const express = require("express");
const router = express.Router();
const db = require("../config/db");
const auth = require("../middleware/auth");

// Columns we expose to the customer (admin_notes intentionally excluded).
const PUBLIC_COLUMNS = `
  id, user_id, event_type, guest_count, event_date, event_location,
  menu_preference, additional_notes, status, submitted_at, updated_at,
  cancelled_at, cancellation_reason, quoted_price
`;

// CREATE CATERING REQUEST
router.post("/", auth, async (req, res) => {
  const userId = req.user.id;

  const {
    event_type,
    guest_count,
    event_date,
    event_location,
    menu_preference,
    additional_notes,
  } = req.body;

  try {
    if (!event_type || !guest_count || !event_date || !event_location) {
      return res.status(400).json({
        message:
          "event_type, guest_count, event_date, and event_location are required",
      });
    }

    if (guest_count <= 0) {
      return res
        .status(400)
        .json({ message: "guest_count must be greater than 0" });
    }

    const [result] = await db.query(
      `INSERT INTO catering_request
      (user_id, event_type, guest_count, event_date, event_location, menu_preference, additional_notes, status, submitted_at)
      VALUES (?, ?, ?, ?, ?, ?, ?, ?, NOW())`,
      [
        userId,
        event_type,
        guest_count,
        event_date,
        event_location,
        menu_preference || null,
        additional_notes || null,
        "pending",
      ]
    );

    await db.query(
      `INSERT INTO catering_request_history
        (catering_request_id, previous_status, new_status, changed_by, note)
       VALUES (?, NULL, 'pending', ?, 'Request submitted')`,
      [result.insertId, userId]
    );

    res.status(201).json({
      message: "Catering request submitted successfully",
      cateringRequestId: result.insertId,
    });
  } catch (error) {
    console.error(error);
    res.status(500).json({
      message: "Error submitting catering request",
    });
  }
});

// GET MY CATERING REQUESTS
router.get("/my", auth, async (req, res) => {
  const userId = req.user.id;

  try {
    const [requests] = await db.query(
      `SELECT ${PUBLIC_COLUMNS} FROM catering_request
       WHERE user_id = ?
       ORDER BY submitted_at DESC`,
      [userId]
    );

    res.json(requests);
  } catch (error) {
    console.error(error);
    res.status(500).json({
      message: "Error fetching catering requests",
    });
  }
});

// GET CATERING REQUEST BY ID
router.get("/:id", auth, async (req, res) => {
  const userId = req.user.id;
  const requestId = req.params.id;

  try {
    const [rows] = await db.query(
      `SELECT ${PUBLIC_COLUMNS} FROM catering_request
       WHERE id = ? AND user_id = ?`,
      [requestId, userId]
    );

    if (rows.length === 0) {
      return res.status(404).json({
        message: "Catering request not found",
      });
    }

    res.json(rows[0]);
  } catch (error) {
    console.error(error);
    res.status(500).json({
      message: "Error fetching catering request",
    });
  }
});

// GET STATUS HISTORY (timeline)
router.get("/:id/history", auth, async (req, res) => {
  const userId = req.user.id;
  const requestId = req.params.id;

  try {
    const [own] = await db.query(
      `SELECT id FROM catering_request WHERE id = ? AND user_id = ?`,
      [requestId, userId]
    );
    if (own.length === 0) {
      return res.status(404).json({ message: "Catering request not found" });
    }

    const [history] = await db.query(
      `SELECT id, previous_status, new_status, changed_by, note, changed_at
       FROM catering_request_history
       WHERE catering_request_id = ?
       ORDER BY changed_at ASC, id ASC`,
      [requestId]
    );

    res.json(history);
  } catch (error) {
    console.error(error);
    res.status(500).json({ message: "Error fetching history" });
  }
});

// EDIT REQUEST — only allowed while status is 'pending'
router.put("/:id", auth, async (req, res) => {
  const userId = req.user.id;
  const requestId = req.params.id;

  const {
    event_type,
    guest_count,
    event_date,
    event_location,
    menu_preference,
    additional_notes,
  } = req.body;

  try {
    if (!event_type || !guest_count || !event_date || !event_location) {
      return res.status(400).json({
        message:
          "event_type, guest_count, event_date, and event_location are required",
      });
    }
    if (guest_count <= 0) {
      return res
        .status(400)
        .json({ message: "guest_count must be greater than 0" });
    }

    const [rows] = await db.query(
      `SELECT id, status FROM catering_request WHERE id = ? AND user_id = ?`,
      [requestId, userId]
    );
    if (rows.length === 0) {
      return res.status(404).json({ message: "Catering request not found" });
    }
    if (rows[0].status !== "pending") {
      return res.status(409).json({
        message: `Cannot edit a request with status '${rows[0].status}'`,
      });
    }

    await db.query(
      `UPDATE catering_request
       SET event_type = ?, guest_count = ?, event_date = ?, event_location = ?,
           menu_preference = ?, additional_notes = ?
       WHERE id = ? AND user_id = ?`,
      [
        event_type,
        guest_count,
        event_date,
        event_location,
        menu_preference || null,
        additional_notes || null,
        requestId,
        userId,
      ]
    );

    res.json({ message: "Catering request updated successfully" });
  } catch (error) {
    console.error(error);
    res.status(500).json({ message: "Error updating catering request" });
  }
});

// CANCEL REQUEST — allowed while status is 'pending' or 'approved'
router.put("/:id/cancel", auth, async (req, res) => {
  const userId = req.user.id;
  const requestId = req.params.id;
  const { reason } = req.body;

  try {
    const [rows] = await db.query(
      `SELECT id, status FROM catering_request WHERE id = ? AND user_id = ?`,
      [requestId, userId]
    );
    if (rows.length === 0) {
      return res.status(404).json({ message: "Catering request not found" });
    }

    const previous = rows[0].status;
    if (previous !== "pending" && previous !== "approved") {
      return res.status(409).json({
        message: `Cannot cancel a request with status '${previous}'`,
      });
    }

    await db.query(
      `UPDATE catering_request
       SET status = 'cancelled', cancelled_at = NOW(), cancellation_reason = ?
       WHERE id = ?`,
      [reason || null, requestId]
    );

    await db.query(
      `INSERT INTO catering_request_history
        (catering_request_id, previous_status, new_status, changed_by, note)
       VALUES (?, ?, 'cancelled', ?, ?)`,
      [requestId, previous, userId, reason || null]
    );

    res.json({ message: "Catering request cancelled" });
  } catch (error) {
    console.error(error);
    res.status(500).json({ message: "Error cancelling catering request" });
  }
});

module.exports = router;
