.PHONY: start-issue pr release release-hotfix sync-main update-dev-tools setup flag-new flag-sync flag-list

start-issue:
	@SCRIPT_DIR="$$(cd "$$(dirname "$$(realpath $(lastword $(MAKEFILE_LIST)))")/scripts" && pwd)"; \
	$$SCRIPT_DIR/start-issue.sh $(word 2, $(MAKECMDGOALS))

pr:
	@SCRIPT_DIR="$$(cd "$$(dirname "$$(realpath $(lastword $(MAKEFILE_LIST)))")/scripts" && pwd)"; \
	$$SCRIPT_DIR/pr.sh

release:
	@SCRIPT_DIR="$$(cd "$$(dirname "$$(realpath $(lastword $(MAKEFILE_LIST)))")/scripts" && pwd)"; \
	$$SCRIPT_DIR/release.sh $(word 2, $(MAKECMDGOALS))

release-hotfix:
	@SCRIPT_DIR="$$(cd "$$(dirname "$$(realpath $(lastword $(MAKEFILE_LIST)))")/scripts" && pwd)"; \
	$$SCRIPT_DIR/release-hotfix.sh

sync-main:
	@SCRIPT_DIR="$$(cd "$$(dirname "$$(realpath $(lastword $(MAKEFILE_LIST)))")/scripts" && pwd)"; \
	$$SCRIPT_DIR/sync-main.sh

update-dev-tools:
	@SCRIPT_DIR="$$(cd "$$(dirname "$$(realpath $(lastword $(MAKEFILE_LIST)))")/scripts" && pwd)"; \
	$$SCRIPT_DIR/update-dev-tools.sh

setup:
	@SCRIPT_DIR="$$(cd "$$(dirname "$$(realpath $(lastword $(MAKEFILE_LIST)))")/scripts" && pwd)"; \
	$$SCRIPT_DIR/setup.sh $(word 2, $(MAKECMDGOALS))

flag-new:
	@SCRIPT_DIR="$$(cd "$$(dirname "$$(realpath $(lastword $(MAKEFILE_LIST)))")/scripts" && pwd)"; \
	$$SCRIPT_DIR/flag-new.sh $(word 2, $(MAKECMDGOALS))

flag-sync:
	@SCRIPT_DIR="$$(cd "$$(dirname "$$(realpath $(lastword $(MAKEFILE_LIST)))")/scripts" && pwd)"; \
	$$SCRIPT_DIR/flag-sync.sh

flag-list:
	@SCRIPT_DIR="$$(cd "$$(dirname "$$(realpath $(lastword $(MAKEFILE_LIST)))")/scripts" && pwd)"; \
	$$SCRIPT_DIR/flag-list.sh

%:
	@:
