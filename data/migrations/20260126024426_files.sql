-- +goose Up
-- +goose StatementBegin
CREATE TABLE IF NOT EXISTS files
(
    id            INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
    machine_id    TEXT    NOT NULL,
    client_id     TEXT    NOT NULL,
    timestamp     INTEGER NOT NULL, -- Unix timestamp (seconds since epoch, UTC)
    file_path     TEXT    NOT NULL,
    is_directory  BOOLEAN NOT NULL DEFAULT 0,
    size_bytes    INTEGER NOT NULL DEFAULT 0,
    modified_time INTEGER,          -- Unix timestamp (seconds since epoch, UTC)
    scanned_at    INTEGER NOT NULL, -- Unix timestamp (seconds since epoch, UTC)
    FOREIGN KEY (machine_id) REFERENCES machines (id) ON DELETE CASCADE,
    UNIQUE (machine_id, timestamp, file_path)
    );
-- +goose StatementEnd

-- +goose StatementBegin
CREATE INDEX idx_files_machine_snapshot
    ON files (machine_id, timestamp);
-- +goose StatementEnd

-- +goose StatementBegin
CREATE INDEX idx_files_path
    ON files (machine_id, timestamp, file_path);
-- +goose StatementEnd

-- +goose StatementBegin
CREATE INDEX idx_files_parent_path
    ON files (machine_id, timestamp, is_directory);
-- +goose StatementEnd

-- +goose Down
-- +goose StatementBegin
DROP TABLE IF EXISTS files;
-- +goose StatementEnd