.PHONY: start-feature finish-feature tag-release

start-feature:
	@./scripts/start-feature.sh $(name)

finish-feature:
	@./scripts/finish-feature.sh $(name)

tag-release:
	@./scripts/tag-release.sh $(version)

update-dev-tools:
	@./scripts/update-dev-tools.sh
