-- +goose Up
-- +goose StatementBegin
CREATE TABLE machines
(
    id            TEXT PRIMARY KEY,
    name          TEXT    NOT NULL,
    last_modified INTEGER NOT NULL,
    os            TEXT    NOT NULL,
    agent_version TEXT    NOT NULL,
    metadata      BLOB
);
-- +goose StatementEnd

-- +goose Down
-- +goose StatementBegin
DROP TABLE machines
-- +goose StatementEnd
