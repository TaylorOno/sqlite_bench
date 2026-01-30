package sql

import (
	"context"
	"database/sql"
	"fmt"
	"os"
	"path/filepath"
	"sqlite_bench/data/migrations"
	"testing"
	"time"

	"github.com/pressly/goose/v3"
	"github.com/pressly/goose/v3/database"

	_ "github.com/tursodatabase/libsql-client-go/libsql"
	_ "modernc.org/sqlite"
)

func setupFilesBenchmarkDB(b *testing.B) *sql.DB {
	b.Helper()
	dbPath := filepath.Join(os.TempDir(), fmt.Sprintf("bench_%d.db", time.Now().UnixNano()))
	dbFile := fmt.Sprintf("file:%s", dbPath)

	db, err := sql.Open("libsql", dbFile)
	if err != nil {
		b.Fatalf("open db: %v", err)
	}

	ctx := context.Background()
	provider, err := goose.NewProvider(database.DialectSQLite3, db, migrations.Embed)
	if err != nil {
		_ = db.Close()
		b.Fatalf("create goose provider: %v", err)
	}
	if _, err := provider.Up(ctx); err != nil {
		_ = db.Close()
		b.Fatalf("run migrations: %v", err)
	}

	if _, err := db.Exec("PRAGMA journal_mode=WAL"); err != nil {
		_ = db.Close()
		b.Fatalf("set WAL mode: %v", err)
	}
	if _, err := db.Exec("PRAGMA synchronous=NORMAL"); err != nil {
		_ = db.Close()
		b.Fatalf("set synchronous: %v", err)
	}
	if _, err := db.Exec("PRAGMA busy_timeout=5000"); err != nil {
		_ = db.Close()
		b.Fatalf("set busy_timeout: %v", err)
	}

	db.SetMaxOpenConns(1)

	return db
}

func BenchmarkFilesSingleInsert(b *testing.B) {
	db := setupFilesBenchmarkDB(b)
	defer db.Close()

	q := New(db)
	ctx, cancel := context.WithCancel(context.Background())
	defer cancel()

	b.ReportAllocs()
	b.ResetTimer()

	b.RunParallel(func(pb *testing.PB) {
		i := 0
		for pb.Next() {
			if err := q.InsertFile(ctx, InsertFileParams{
				MachineID:   fmt.Sprintf("machine-%v-%v", i, time.Now().UnixNano()),
				ClientID:    fmt.Sprintf("client-%v-%v", i, time.Now().UnixNano()),
				Timestamp:   time.Now().Unix(),
				FilePath:    fmt.Sprintf("/path/%v-%v", i, time.Now().UnixNano()),
				IsDirectory: false,
				SizeBytes:   1,
			}); err != nil {
				b.Fatalf("insert snapshot file: %v", err)
			}
			i++
		}
	})
}
