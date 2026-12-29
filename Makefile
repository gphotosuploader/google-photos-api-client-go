# Used for temporary files such as coverage files.
TMP_DIR ?= .tmp

COVERAGE_FILE := $(TMP_DIR)/coverage.txt
COVERAGE_HTML_FILE := $(TMP_DIR)/coverage.html

# Keep in sync with GOLANGCI_LINT_VERSION in .github/workflows/lint.yml.
GOLANGCI_VERSION := 2.15.0
# The version is part of the path, so bumping GOLANGCI_VERSION triggers a reinstall.
GOLANGCI := $(TMP_DIR)/golangci-lint-v$(GOLANGCI_VERSION)/golangci-lint

UNAME_OS := $(shell uname -s)
UNAME_ARCH := $(shell uname -m)
ifeq ($(UNAME_ARCH),x86_64)
ifeq ($(UNAME_OS),Darwin)
OPEN_CMD := open
endif
ifeq ($(UNAME_OS),Linux)
OPEN_CMD := xdg-open
endif
endif

.DEFAULT_GOAL := help
.PHONY: test
test: ## Run all the tests
	@echo "--> Running tests..."
	@mkdir -p $(dir $(COVERAGE_FILE))
	@go test -covermode=atomic -coverprofile=$(COVERAGE_FILE) -race -failfast -timeout=30s ./...

.PHONY: cover
cover: ## Run all the tests with coverage and create an HTML report (OPEN=1 to open it)
	@echo "--> Running tests with coverage..."
	@mkdir -p $(TMP_DIR)
	@go test $(TEST_FLAGS) -covermode=atomic -coverprofile=$(COVERAGE_FILE) $(PKGS)
	@go tool cover -func=$(COVERAGE_FILE) | tail -n 1
	@go tool cover -html=$(COVERAGE_FILE) -o $(COVERAGE_HTML_FILE)
	@echo "--> HTML coverage report created at $(COVERAGE_HTML_FILE)"
ifdef OPEN
	@$(OPEN_CMD) $(COVERAGE_HTML_FILE)
endif

build: clean ## Build the app
	@echo "--> Building..."
	@go build ./...

.PHONY: clean
clean: ## Clean all built artifacts
	@echo "--> Cleaning all built artifacts..."
	@rm -f $(GOLANGCI) $(COVERAGE_FILE) $(COVERAGE_HTML_FILE)
	@go clean
	@go mod tidy -v

$(GOLANGCI):
	@echo "--> Installing golangci-lint v$(GOLANGCI_VERSION)..."
	@mkdir -p $(dir $(GOLANGCI))
	@# Use the install script from the release tag, not master, so it matches the release assets.
	@curl -sSfL https://raw.githubusercontent.com/golangci/golangci-lint/v$(GOLANGCI_VERSION)/install.sh | sh -s -- -b $(dir $(GOLANGCI)) v$(GOLANGCI_VERSION)

.PHONY: lint
lint: $(GOLANGCI) ## Run linter
	@echo "--> Running linter golangci-lint v$(GOLANGCI_VERSION)..."
	@$(GOLANGCI) run

.PHONY: ci
ci: lint cover ## Run all the tests and code checks

.PHONY: help
help: ## Show this help
	@grep -E '^[a-zA-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) | sort | awk 'BEGIN {FS = ":.*?## "}; {printf "\033[36m%-30s\033[0m %s\n", $$1, $$2}'
