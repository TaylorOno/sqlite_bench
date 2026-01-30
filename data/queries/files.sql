-- name: InsertFile :exec
INSERT INTO files (
    machine_id, client_id, timestamp, file_path,
    is_directory, size_bytes, modified_time, scanned_at
) VALUES (?, ?, ?, ?, ?, ?, ?, ?)
ON CONFLICT (machine_id, timestamp, file_path)
DO UPDATE SET
    size_bytes = excluded.size_bytes,
    modified_time = excluded.modified_time,
    scanned_at = excluded.scanned_at;

-- name: GetFilesByPath :many
SELECT * FROM files
WHERE machine_id = ?
  AND timestamp = ?
  AND file_path LIKE ?
ORDER BY is_directory DESC, file_path ASC;