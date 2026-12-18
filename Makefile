DOMAIN := edupage_menu
NAME := "EduPage Menu"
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
	@echo "make publish                  git push main + push current manifest version tag + create release"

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
	git tag -a "$$ver" -m "$(NAME) $$ver"; \
	echo "Tagged $$ver — run: make publish"

publish:
	@ver=$$(python3 -c "import json; print(json.load(open('$(MANIFEST)'))['version'])"); \
	git rev-parse -q --verify "refs/tags/$$ver" >/dev/null || (echo "No tag $$ver — run: make release"; exit 1); \
	git push origin main; \
	git push origin "$$ver"; \
	if gh release view "$$ver" >/dev/null 2>&1; then \
		echo "GitHub release $$ver already exists."; \
	else \
		gh release create "$$ver" --title "$(NAME) $$ver" --generate-notes; \
	fi