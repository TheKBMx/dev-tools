.PHONY: start-feature finish-feature release tag-release start-hotfix release-hotfix update-dev-tools deploy-feature cleanup-feature setup-feature-deploy setup-feature-loadbalancer

start-feature:
	@SCRIPT_DIR="$$(cd "$$(dirname "$$(realpath $(lastword $(MAKEFILE_LIST)))")/scripts" && pwd)"; \
	$$SCRIPT_DIR/start-feature.sh $(word 2, $(MAKECMDGOALS))

finish-feature:
	@SCRIPT_DIR="$$(cd "$$(dirname "$$(realpath $(lastword $(MAKEFILE_LIST)))")/scripts" && pwd)"; \
	$$SCRIPT_DIR/finish-feature.sh $(word 2, $(MAKECMDGOALS))

release:
	@SCRIPT_DIR="$$(cd "$$(dirname "$$(realpath $(lastword $(MAKEFILE_LIST)))")/scripts" && pwd)"; \
	$$SCRIPT_DIR/release.sh

tag-release:
	@SCRIPT_DIR="$$(cd "$$(dirname "$$(realpath $(lastword $(MAKEFILE_LIST)))")/scripts" && pwd)"; \
	$$SCRIPT_DIR/tag-release.sh

start-hotfix:
	@SCRIPT_DIR="$$(cd "$$(dirname "$$(realpath $(lastword $(MAKEFILE_LIST)))")/scripts" && pwd)"; \
	$$SCRIPT_DIR/start-hotfix.sh $(word 2, $(MAKECMDGOALS))

release-hotfix:
	@SCRIPT_DIR="$$(cd "$$(dirname "$$(realpath $(lastword $(MAKEFILE_LIST)))")/scripts" && pwd)"; \
	$$SCRIPT_DIR/release-hotfix.sh $(word 2, $(MAKECMDGOALS))

update-dev-tools:
	@SCRIPT_DIR="$$(cd "$$(dirname "$$(realpath $(lastword $(MAKEFILE_LIST)))")/scripts" && pwd)"; \
	$$SCRIPT_DIR/update-dev-tools.sh

deploy-feature:
	@SCRIPT_DIR="$$(cd "$$(dirname "$$(realpath $(lastword $(MAKEFILE_LIST)))")/scripts" && pwd)"; \
	$$SCRIPT_DIR/deploy-feature.sh $(word 2, $(MAKECMDGOALS)) $(word 3, $(MAKECMDGOALS)) $(word 4, $(MAKECMDGOALS))

cleanup-feature:
	@SCRIPT_DIR="$$(cd "$$(dirname "$$(realpath $(lastword $(MAKEFILE_LIST)))")/scripts" && pwd)"; \
	$$SCRIPT_DIR/cleanup-feature.sh $(word 2, $(MAKECMDGOALS)) $(word 3, $(MAKECMDGOALS)) $(word 4, $(MAKECMDGOALS))

setup-feature-deploy:
	@SCRIPT_DIR="$$(cd "$$(dirname "$$(realpath $(lastword $(MAKEFILE_LIST)))")/scripts" && pwd)"; \
	$$SCRIPT_DIR/setup-feature-deploy.sh $(word 2, $(MAKECMDGOALS))

setup-feature-loadbalancer:
	@SCRIPT_DIR="$$(cd "$$(dirname "$$(realpath $(lastword $(MAKEFILE_LIST)))")/scripts" && pwd)"; \
	$$SCRIPT_DIR/setup-feature-loadbalancer.sh $(word 2, $(MAKECMDGOALS)) $(word 3, $(MAKECMDGOALS)) $(word 4, $(MAKECMDGOALS))

%:
	@:
