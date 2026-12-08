.POSIX:
.PHONY: default build switch diff update fmt check install ssh-keygen clean

default: diff switch

build:
	./scripts/rebuild.py build --flake '.#$(host)'

diff: build
	nix run nixpkgs#dix -- \
		--verbose \
		/nix/var/nix/profiles/system ./result

switch:
	sudo ./scripts/rebuild.py switch --flake '.#$(host)'

update:
	nix flake update

fmt:
	nix run nixpkgs#nixfmt-tree

check:
	nix flake check

install:
	# This consumes significant memory on the live USB because dependencies are
	# downloaded to tmpfs. The configuration must be small, or the machine must
	# have a lot of RAM.
	sudo disko-install \
		--write-efi-boot-entries \
		--flake '.#$(host)' \
		--disk main '$(disk)'
    @echo ""
	@echo "==============================================================="
	@echo " Installation complete. IMPORTANT — before using the system:"
	@echo ""
	@echo "  1. Reboot into the newly installed system."
	@echo "  2. Log in as your user, open a terminal, and run:"
	@echo ""
	@echo "       git clone https://github.com/A-C-84/And-Z13-Dotfiles.git ~/Projects/dotfiles"
	@echo "       cd ~/Projects/dotfiles"
	@echo "       make switch host=$(host)"
	@echo ""
	@echo " Reason: modules/dotfiles/default.nix hardcodes the checkout path"
	@echo " to ~/Projects/dotfiles. Until the repo lives there, Home Manager's"
	@echo " symlinks to the dotfiles are broken and niri/zsh/bat/etc. will"
	@echo " not load their configurations."
	@echo "==============================================================="
	@echo ""

ssh-keygen:
	ssh-tpm-keygen

clean:
	nix-collect-garbage --delete-old --log-format bar
