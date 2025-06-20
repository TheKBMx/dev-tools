.PHONY: start-feature finish-feature release tag-release start-hotfix release-hotfix update-dev-tools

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

release-hotfix:
	@.dev-tools/scripts/release-hotfix.sh $(word 2, $(MAKECMDGOALS))

update-dev-tools:
	@.dev-tools/scripts/update-dev-tools.sh

# This is a catch-all target that does nothing.
# It's used to prevent make from running the default target.
%:
	@: