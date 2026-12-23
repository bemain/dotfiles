#!/bin/sh
# Seeds a fresh agents-home volume with agent state only. Run inside a throwaway helper
# container with the host home read-only at /src, the volume at /dst and this folder at /cfg.
set -eu
cd /src

rsync -aHAX --exclude '/.openrig/run/' --exclude '/.openrig/daemon.json' \
  .openrig .claude .claude.json /dst/

# Rig specs belong to the agents: copied once, versioned in their own repository.
rsync -a --exclude 'rig.yaml.bak-*' rigs /dst/
if [ ! -d /dst/rigs/.git ]; then
  git -C /dst/rigs init -q -b main
  git -C /dst/rigs -c user.name=openrig-agents -c user.email=agents@localhost add -A
  git -C /dst/rigs -c user.name=openrig-agents -c user.email=agents@localhost \
    commit -q -m 'chore: import rig specs from the host at the container migration'
fi

# Create the chezmoi mount point as the user; podman would otherwise create ~/.local as root.
mkdir -p /dst/.local/share/chezmoi

mkdir -p /dst/.config/git /dst/.ssh
cp /cfg/home/gitconfig /dst/.config/git/config
cp /cfg/home/gitignore /dst/.config/git/ignore
cp /cfg/home/zshrc /dst/.zshrc
cp /cfg/home/shellenv /dst/.shellenv
echo '. ~/.shellenv' > /dst/.zshenv
echo '. ~/.shellenv' > /dst/.bashrc
if [ -d .config/critterbug ]; then rsync -a .config/critterbug /dst/.config/; fi

chmod 700 /dst/.ssh
if [ ! -f /dst/.ssh/agents-signing ]; then
  ssh-keygen -q -t ed25519 -N '' -C 'openrig-agents signing key' -f /dst/.ssh/agents-signing
fi
EMAIL=$(git config -f /dst/.config/git/config user.email)
echo "$EMAIL $(cat /dst/.ssh/agents-signing.pub)" > /dst/.ssh/allowed_signers
echo seed-done
