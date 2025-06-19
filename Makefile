.PHONY: start-feature finish-feature tag-release start-hotfix finish-hotfix update-dev-tools

start-feature:
	@.dev-tools/scripts/start-feature.sh $(word 2, $(MAKECMDGOALS))

finish-feature:
	@.dev-tools/scripts/finish-feature.sh $(word 2, $(MAKECMDGOALS))

release:
	@.dev-tools/scripts/release.sh

tag-release:
	@.dev-tools/scripts/tag-release.sh

start-hotfix:
	@.dev-tools/scripts/start-hotfix.sh $(word 2, $(MAKECMDGOALS))

finish-hotfix:
	@.dev-tools/scripts/finish-hotfix.sh $(word 2, $(MAKECMDGOALS))

update-dev-tools:
	@.dev-tools/scripts/update-dev-tools.sh

# This is a catch-all target that does nothing.
# It's used to prevent make from running the default target.
%:
	@: