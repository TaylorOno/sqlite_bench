# ==================================================================================== #
# DEVELOPMENT
# ==================================================================================== #

## generate: generate sql
.PHONY: generate
generate:
	go tool sqlc generate

## test: run all tests
.PHONY: test
test:
	go test -v -race -buildvcs ./...

## test/cover: run all tests and display coverage
.PHONY: test/cover
test/cover:
	go test -v -race -buildvcs -coverprofile=/tmp/coverage.out ./...
	go tool cover -html=/tmp/coverage.out

## test/bench: run all benchmark tests
.PHONY: test/bench
test/bench:
	go test ./sql -bench=. -benchtime=1s