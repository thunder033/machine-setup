#!/bin/zsh
# only applies to macOS
if [[ "$OSTYPE" != darwin* ]]; then
  echo "not macOS, skipping mac-setup"
  exit 0
fi

source "${0:A:h}/setup/lib.sh"
eval "$("$HOMEBREW_PATH"/bin/brew shellenv zsh)"

brew list bluesnooze &>/dev/null || brew install bluesnooze # turns off Bluetooth during sleep
for cask in 1password ungoogled-chromium phpstorm visual-studio-code signal fork; do
  brew list --cask "$cask" &>/dev/null || brew install --cask "$cask"
done

# Fork diff/merge tools -> PhpStorm (8 = Custom); Fork reads these at launch, so restart it if running
fork_domain=com.DanPristupov.Fork
phpstorm_bin="$HOMEBREW_PATH/bin/phpstorm"
defaults write "$fork_domain" externalDiffTool -int 8
defaults write "$fork_domain" externalDiffToolCustomPath -string "$phpstorm_bin"
defaults write "$fork_domain" externalDiffToolCustomArguments -array diff '$LOCAL' '$REMOTE'
defaults write "$fork_domain" mergeTool -int 8
defaults write "$fork_domain" externalMergeToolCustomPath -string "$phpstorm_bin"
defaults write "$fork_domain" externalMergeToolCustomArguments -array merge '$LOCAL' '$REMOTE' '$BASE' '$MERGED'

# Swift toolchain (Xcode Command Line Tools); the installer is a GUI prompt, so wait for it to finish
if ! xcode-select -p &>/dev/null; then
  xcode-select --install
  until xcode-select -p &>/dev/null; do sleep 5; done
fi

# labels windows in Mission Control; built from source (needs Swift from Xcode CLT)
# release 1.0.2 draws no chips on macOS 27, so this is the commit of upstream PR #11 (namchind/MissionControlBuddy) from the thamrx fork
# switch back to the upstream release tag once #11 is merged and released
mcb_ref=15f6fb19bf75ed89c83d9e5e803a9df9f10f8c0a
mcb_marker=~/.local/state/mission-control-buddy-ref
if [[ ! -d /Applications/MissionControlBuddy.app || "$(cat "$mcb_marker" 2>/dev/null)" != "$mcb_ref" ]]; then
  mcb_dir="$(mktemp -d)"
  git -C "$mcb_dir" init -q &&
    git -C "$mcb_dir" fetch -q --depth 1 https://github.com/thamrx/MissionControlBuddy "$mcb_ref" &&
    git -C "$mcb_dir" checkout -q FETCH_HEAD &&
    (cd "$mcb_dir" && ./build_app.sh --install) &&
    { mkdir -p "${mcb_marker:h}"; echo "$mcb_ref" > "$mcb_marker"; }
  rm -rf "$mcb_dir"
fi

# remap Home/End to move to the beginning/end of a line (takes effect in newly launched apps)
mkdir -p ~/Library/KeyBindings
cat > ~/Library/KeyBindings/DefaultKeyBinding.dict <<'DICT'
{
    "\UF729"  = "moveToBeginningOfLine:";
    "\UF72B"  = "moveToEndOfLine:";
    "$\UF729" = "moveToBeginningOfLineAndModifySelection:";
    "$\UF72B" = "moveToEndOfLineAndModifySelection:";
}
DICT
