.PHONY: start-feature finish-feature release tag-release start-hotfix release-hotfix update-dev-tools

define RUN_SCRIPT =
	@SCRIPT_DIR="$$(cd "$$(dirname "$$(realpath $(lastword $(MAKEFILE_LIST)))")/scripts" && pwd)"; \
	$$SCRIPT_DIR/$(1)
endef

start-feature:
	$(call RUN_SCRIPT,start-feature.sh $(word 2, $(MAKECMDGOALS)))

finish-feature:
	$(call RUN_SCRIPT,finish-feature.sh $(word 2, $(MAKECMDGOALS)))

release:
	$(call RUN_SCRIPT,release.sh)

tag-release:
	$(call RUN_SCRIPT,tag-release.sh)

start-hotfix:
	$(call RUN_SCRIPT,start-hotfix.sh $(word 2, $(MAKECMDGOALS)))

release-hotfix:
	$(call RUN_SCRIPT,release-hotfix.sh $(word 2, $(MAKECMDGOALS)))

update-dev-tools:
	$(call RUN_SCRIPT,update-dev-tools.sh)

%:
	@:
