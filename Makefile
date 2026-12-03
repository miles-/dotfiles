.PHONY: aerospace alacritty bat bin brew btop check deps dunst font i3 linux mac mac-defaults mako nvim sketchybar spotify sway tmux waybar x zsh

brew:
	brew bundle

# Bootstrap external dependencies not managed by symlinks or brew
deps:
	[ -d ${HOME}/.oh-my-zsh ] || git clone https://github.com/ohmyzsh/ohmyzsh.git ${HOME}/.oh-my-zsh
	[ -d ${HOME}/.oh-my-zsh/custom/plugins/zsh-autosuggestions ] || git clone https://github.com/zsh-users/zsh-autosuggestions ${HOME}/.oh-my-zsh/custom/plugins/zsh-autosuggestions
	[ -d ${HOME}/.oh-my-zsh/custom/plugins/zsh-syntax-highlighting ] || git clone https://github.com/zsh-users/zsh-syntax-highlighting ${HOME}/.oh-my-zsh/custom/plugins/zsh-syntax-highlighting
	[ -d ${HOME}/.tmux/plugins/tpm ] || git clone https://github.com/tmux-plugins/tpm ${HOME}/.tmux/plugins/tpm

aerospace:
	ln -fs $(CURDIR)/aerospace/aerospace.toml ${HOME}/.aerospace.toml

alacritty:
	mkdir -p ${HOME}/.config/alacritty
	mkdir -p ${HOME}/.config/alacritty/catppuccin
	ln -fs $(CURDIR)/alacritty/alacritty.toml ${HOME}/.config/alacritty/alacritty.toml
	ln -fs $(CURDIR)/alacritty/catppuccin/catppuccin-mocha.toml ${HOME}/.config/alacritty/catppuccin/catppuccin-mocha.toml

bat:
	mkdir -p ${HOME}/.config/bat
	ln -fs $(CURDIR)/bat/config ${HOME}/.config/bat/config
	ln -fns $(CURDIR)/bat/catppuccin/themes ${HOME}/.config/bat/themes
	bat cache --build

bin:
	mkdir -p ${HOME}/bin
	# add aliases for things in bin
	ln -fs $(CURDIR)/bin/bat_icon.sh ${HOME}/bin/bat_icon.sh
	ln -fs $(CURDIR)/bin/conky-i3bar ${HOME}/bin/conky-i3bar
	ln -fs $(CURDIR)/bin/record_sound.sh ${HOME}/bin/record_sound.sh
	ln -fs $(CURDIR)/bin/spotify-nowplaying.sh ${HOME}/bin/spotify-nowplaying.sh
	ln -fs $(CURDIR)/bin/weather.sh ${HOME}/bin/weather.sh

btop:
	mkdir -p ${HOME}/.config/btop/themes
	ln -fs $(CURDIR)/btop/catppuccin/themes/catppuccin_mocha.theme ${HOME}/.config/btop/themes/catppuccin_mocha.theme

dunst:
	mkdir -p ${HOME}/.config/dunst
	# add alias for dunst
	ln -fs $(CURDIR)/dunst/dunstrc ${HOME}/.config/dunst/dunstrc

font:
	mkdir -p ${HOME}/.config/fontconfig
	ln -fs $(CURDIR)/font/fonts.conf ${HOME}/.config/fontconfig/fonts.conf

i3:
	mkdir -p ${HOME}/.config/i3
	mkdir -p ${HOME}/.config/i3status
	# add aliases for i3
	ln -fs $(CURDIR)/i3/config ${HOME}/.config/i3/config
	ln -fs $(CURDIR)/i3/i3status ${HOME}/.config/i3status/config

linux: deps alacritty bin btop dunst font i3 mako nvim spotify sway tmux waybar x zsh

mac: brew deps aerospace alacritty bat btop nvim sketchybar tmux zsh mac-defaults

# macOS preferences
mac-defaults:
	# auto-hide the menu bar (sketchybar replaces it)
	defaults write NSGlobalDomain _HIHideMenuBar -bool true
	defaults write com.apple.controlcenter AutoHideMenuBarOption -int 0
	# show the menu bar background instead of a transparent bar
	defaults write NSGlobalDomain SLSMenuBarUseBlurredAppearance -bool true
	# near-square window corners (undocumented; 0 had no effect on 27.2)
	defaults write NSGlobalDomain NSConvolutionOverride1 -float 1
	# hide the Dock: auto-hide with a delay too long to trigger by hovering
	defaults write com.apple.dock autohide -bool true
	defaults write com.apple.dock autohide-delay -float 1000
	# don't show files on the desktop (they stay in ~/Desktop)
	defaults write com.apple.finder CreateDesktop -bool false
	# save screenshots to ~/screenshots
	mkdir -p ${HOME}/screenshots
	# written the way the screenshot toolbar saves them; on 27.2 "location" alone was ignored
	defaults write com.apple.screencapture location -string "~/screenshots"
	defaults write com.apple.screencapture location-screenshot -string "~/screenshots"
	defaults write com.apple.screencapture location-screenrecording -string "~/screenshots"
	# recommended by AeroSpace (https://nikitabobko.github.io/AeroSpace/guide and /goodies)
	# move windows by ctrl+cmd dragging anywhere
	defaults write NSGlobalDomain NSWindowShouldDragOnGesture -bool true
	# no window opening animations
	defaults write NSGlobalDomain NSAutomaticWindowAnimationsEnabled -bool false
	# group windows by app in Mission Control
	defaults write com.apple.dock expose-group-apps -bool true
	# turn off "Displays have separate Spaces" (needs logout)
	defaults write com.apple.spaces spans-displays -bool true
	# Chrome shortcuts on ctrl, since AeroSpace uses cmd
	defaults write com.google.Chrome NSUserKeyEquivalents -dict-add \
		"Close Tab" "^w" \
		"Find..." "^f" \
		"New Tab" "^t" \
		"Open Location..." "^l" \
		"Reload This Page" "^r"
	# Safari shortcuts on ctrl (the terminal needs Full Disk Access; skipped without it)
	-defaults write com.apple.Safari NSUserKeyEquivalents -dict-add \
		"Close Tab" "^w" \
		"Find…" "^f" \
		"New Tab" "^t" \
		"Open Location…" "^l" \
		"Reload Page" "^r"
	# keyboard: short delay, fast repeat (needs logout)
	defaults write NSGlobalDomain InitialKeyRepeat -int 15
	defaults write NSGlobalDomain KeyRepeat -int 2
	# natural scrolling off (needs logout)
	defaults write NSGlobalDomain com.apple.swipescrolldirection -bool false
	# Caps Lock acts as Control (needs logout)
	defaults -currentHost write NSGlobalDomain com.apple.keyboard.modifiermapping.0-0-0 -array '<dict><key>HIDKeyboardModifierMappingSrc</key><integer>30064771129</integer><key>HIDKeyboardModifierMappingDst</key><integer>30064771300</integer></dict>'
	# Spotlight search on cmd-d, like dmenu (100 = 'd', 2 = D key code, 1048576 = cmd)
	defaults write com.apple.symbolichotkeys AppleSymbolicHotKeys -dict-add 64 '<dict><key>enabled</key><true/><key>value</key><dict><key>parameters</key><array><integer>100</integer><integer>2</integer><integer>1048576</integer></array><key>type</key><string>standard</string></dict></dict>'
	# screenshots: cmd-shift-3/4/5 move windows in AeroSpace, so save-to-file moves to
	# opt-cmd-shift-3/4, ctrl-cmd-shift-3/4 (clipboard) stay, and the toolbar moves to ctrl-cmd-shift-5
	defaults write com.apple.symbolichotkeys AppleSymbolicHotKeys -dict-add \
		28 '<dict><key>enabled</key><true/><key>value</key><dict><key>parameters</key><array><integer>51</integer><integer>20</integer><integer>1703936</integer></array><key>type</key><string>standard</string></dict></dict>' \
		30 '<dict><key>enabled</key><true/><key>value</key><dict><key>parameters</key><array><integer>52</integer><integer>21</integer><integer>1703936</integer></array><key>type</key><string>standard</string></dict></dict>' \
		184 '<dict><key>enabled</key><true/><key>value</key><dict><key>parameters</key><array><integer>53</integer><integer>23</integer><integer>1441792</integer></array><key>type</key><string>standard</string></dict></dict>'
	/System/Library/PrivateFrameworks/SystemAdministration.framework/Resources/activateSettings -u
	# restart to apply
	-killall Dock
	-killall Finder
	-killall SystemUIServer

mako:
	mkdir -p ${HOME}/.config/mako
	# add alias for mako
	ln -fs $(CURDIR)/mako/config ${HOME}/.config/mako/config

nvim:
	mkdir -p ${HOME}/.config/nvim
	ln -fs $(CURDIR)/nvim/lua ${HOME}/.config/nvim/
	ln -fs $(CURDIR)/nvim/init.lua ${HOME}/.config/nvim/init.lua
	ln -fs $(CURDIR)/nvim/lazy-lock.json ${HOME}/.config/nvim/lazy-lock.json

sketchybar:
	mkdir -p ${HOME}/.config/sketchybar
	ln -fs $(CURDIR)/sketchybar/sketchybarrc ${HOME}/.config/sketchybar/sketchybarrc
	ln -fs $(CURDIR)/sketchybar/plugins ${HOME}/.config/sketchybar

spotify:
	ln -fs $(CURDIR)/spotify/config.yml ${HOME}/.config/spotify-tui/config.yml

sway:
	mkdir -p ${HOME}/.config/sway
	ln -fs $(CURDIR)/sway/config ${HOME}/.config/sway/config

tmux:
	ln -fs $(CURDIR)/tmux/tmux.conf ${HOME}/.tmux.conf

waybar:
	mkdir -p ${HOME}/.config/waybar
	ln -fs $(CURDIR)/waybar/config ${HOME}/.config/waybar/config
	ln -fs $(CURDIR)/waybar/mocha.css ${HOME}/.config/waybar/mocha.css
	ln -fs $(CURDIR)/waybar/style.css ${HOME}/.config/waybar/style.css

x:
	# add aliases for X
	ln -fs $(CURDIR)/x/Xresources ${HOME}/.Xresources
	ln -fs $(CURDIR)/x/xinitrc ${HOME}/.xinitrc
	sudo ln -fs $(CURDIR)/x/30-touchpad.conf /etc/X11/xorg.conf.d/30-touchpad.conf

zsh:
	# add aliases for zsh
	ln -fs $(CURDIR)/zsh/zprofile ${HOME}/.zprofile
	ln -fs $(CURDIR)/zsh/zshrc ${HOME}/.zshrc

check:
	@ok=0; fail=0; \
	check() { \
	  if [ -L "$$2" ] && [ "$$(readlink $$2)" = "$$1" ]; then \
	    echo "  ok  $$2"; ok=$$((ok+1)); \
	  elif [ -e "$$2" ]; then \
	    echo "  BAD $$2 -> $$(readlink $$2  2>/dev/null || echo '(not a symlink)')"; fail=$$((fail+1)); \
	  else \
	    echo "  --  $$2 (missing)"; fail=$$((fail+1)); \
	  fi; \
	}; \
	check $(CURDIR)/aerospace/aerospace.toml ${HOME}/.aerospace.toml; \
	check $(CURDIR)/alacritty/alacritty.toml ${HOME}/.config/alacritty/alacritty.toml; \
	check $(CURDIR)/alacritty/catppuccin/catppuccin-mocha.toml ${HOME}/.config/alacritty/catppuccin/catppuccin-mocha.toml; \
	check $(CURDIR)/bat/config ${HOME}/.config/bat/config; \
	check $(CURDIR)/bat/catppuccin/themes ${HOME}/.config/bat/themes; \
	check $(CURDIR)/btop/catppuccin/themes/catppuccin_mocha.theme ${HOME}/.config/btop/themes/catppuccin_mocha.theme; \
	check $(CURDIR)/nvim/lua ${HOME}/.config/nvim/lua; \
	check $(CURDIR)/nvim/init.lua ${HOME}/.config/nvim/init.lua; \
	check $(CURDIR)/nvim/lazy-lock.json ${HOME}/.config/nvim/lazy-lock.json; \
	check $(CURDIR)/sketchybar/sketchybarrc ${HOME}/.config/sketchybar/sketchybarrc; \
	check $(CURDIR)/sketchybar/plugins ${HOME}/.config/sketchybar/plugins; \
	check $(CURDIR)/tmux/tmux.conf ${HOME}/.tmux.conf; \
	check $(CURDIR)/zsh/zprofile ${HOME}/.zprofile; \
	check $(CURDIR)/zsh/zshrc ${HOME}/.zshrc; \
	echo ""; echo "$$ok ok, $$fail failed"
	@command -v brew >/dev/null && HOMEBREW_BUNDLE_NO_UPGRADE=1 brew bundle check --verbose || true
