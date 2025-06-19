.PHONY: start-feature finish-feature tag-release start-hotfix finish-hotfix update-dev-tools

start-feature:
	@./scripts/start-feature.sh $(word 2, $(MAKECMDGOALS))

finish-feature:
	@./scripts/finish-feature.sh $(word 2, $(MAKECMDGOALS))

tag-release:
	@./scripts/tag-release.sh

start-hotfix:
	@./scripts/start-hotfix.sh $(word 2, $(MAKECMDGOALS))

finish-hotfix:
	@./scripts/finish-hotfix.sh $(word 2, $(MAKECMDGOALS))

update-dev-tools:
	@./scripts/update-dev-tools.sh

# This is a catch-all target that does nothing.
# It's used to prevent make from running the default target.
%:
	@: