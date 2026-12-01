DOMAIN := edupage_menu
SRC := custom_components/$(DOMAIN)/
MANIFEST := $(SRC)manifest.json
BUMP := scripts/bump_manifest.py
RELEASE ?= patch

VERSION := $(shell python3 -c "import json; print(json.load(open('$(MANIFEST)'))['version'])")

.PHONY: help version bump bump-patch bump-minor bump-major release publish

help:
	@echo "make version                  manifest version ($(VERSION))"
	@echo "make bump-patch|minor|major   bump manifest.json only"
	@echo "make release [RELEASE=patch]  bump + git commit + annotated tag (no push)"
	@echo "make publish                  git push main + version tag"
	@echo "  Prefer: GitHub Actions → Release (bump + tag + GitHub Release for HACS)."

version:
	@echo $(VERSION)

bump-patch:
	@$(MAKE) bump RELEASE=patch

bump-minor:
	@$(MAKE) bump RELEASE=minor

bump-major:
	@$(MAKE) bump RELEASE=major

bump:
	@python3 $(BUMP) "$(MANIFEST)" $(RELEASE)

release:
	@test -z "$$(git status --porcelain --untracked-files=no)" || (echo "Commit or stash other changes first."; exit 1)
	@$(MAKE) bump RELEASE=$(RELEASE)
	@ver=$$(python3 -c "import json; print(json.load(open('$(MANIFEST)'))['version'])"); \
	git add "$(MANIFEST)"; \
	git commit -m "chore: release $$ver"; \
	git tag -a "$$ver" -m "EduPage Menu $$ver"; \
	echo "Tagged $$ver — run: make publish"

publish:
	@ver=$$(python3 -c "import json; print(json.load(open('$(MANIFEST)'))['version'])"); \
	git rev-parse -q --verify "refs/tags/$$ver" >/dev/null || (echo "No tag $$ver — run: make release"; exit 1); \
	git push origin main; \
	git push origin "$$ver"