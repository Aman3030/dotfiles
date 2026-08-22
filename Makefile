STOW_PACKAGES := zsh tmux starship mise git editor iterm2
STOW_FLAGS := --no-folding --dir=packages --target=$(HOME)
STOW := $(firstword $(wildcard /opt/homebrew/bin/stow /usr/local/bin/stow))
ifeq ($(STOW),)
STOW := stow
endif

.PHONY: bootstrap install defaults restow unstow dry-run doctor check

bootstrap:
	./bootstrap.sh

install:
	./bootstrap.sh

defaults:
	./macos/apply-iterm-defaults.sh

restow:
	$(STOW) --restow $(STOW_FLAGS) $(STOW_PACKAGES)

unstow:
	$(STOW) --delete $(STOW_FLAGS) $(STOW_PACKAGES)

dry-run:
	$(STOW) --simulate --verbose $(STOW_FLAGS) $(STOW_PACKAGES)

doctor:
	./doctor.sh

check:
	sh -n bootstrap.sh install.sh doctor.sh macos/apply-iterm-defaults.sh packages/editor/.local/bin/editor
	zsh -n packages/zsh/.zshenv packages/zsh/.zprofile packages/zsh/.zshrc
	python3 -m json.tool 'packages/iterm2/Library/Application Support/iTerm2/DynamicProfiles/Productive.json' >/dev/null
	@python_bin=python3; \
	if [ -x /opt/homebrew/bin/python3 ]; then python_bin=/opt/homebrew/bin/python3; \
	elif [ -x /usr/local/bin/python3 ]; then python_bin=/usr/local/bin/python3; fi; \
	"$$python_bin" -c 'import pathlib,tomllib; [tomllib.loads(pathlib.Path(p).read_text()) for p in ["packages/starship/.config/starship.toml", "packages/mise/.config/mise/config.toml"]]'
	git diff --check
