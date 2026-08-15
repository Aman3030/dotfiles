.PHONY: install defaults doctor check

install:
	./install.sh

defaults:
	./install.sh --apply-macos-defaults

doctor:
	./doctor.sh

check:
	sh -n install.sh doctor.sh macos/apply-iterm-defaults.sh
	zsh -n zsh/.zshenv zsh/.zprofile zsh/.zshrc
	python3 -m json.tool iterm2/Productive.json >/dev/null
	python3 -c 'import pathlib,tomllib; [tomllib.loads(p.read_text()) for p in map(pathlib.Path, ["config/starship.toml", "config/mise/config.toml"])]'
