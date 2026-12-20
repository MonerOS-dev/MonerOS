#!/bin/bash
set -e

# Define both target directories
TARGET_DIRS=(
    "$HOME/MonerOS/HotWalletOS/config/includes.chroot/usr/local/bin/binaries"
    "$HOME/MonerOS/ColdWalletOS/config/includes.chroot/usr/local/bin/binaries"
)

echo "=== Initializing Target Directories ==="
for DIR in "${TARGET_DIRS[@]}"; do
    rm -rf "$DIR"
    mkdir -p "$DIR"
    echo "Cleaned and verified path: $DIR"
done

# Temporary build directory
BUILD="/tmp/build-cli"
rm -rf "$BUILD"
mkdir -p "$BUILD"
cd "$BUILD"


########################################
# Monero CLI
########################################
echo "=== Monero CLI ==="
mkdir monero && cd monero

# latest version
#wget https://downloads.getmonero.org/cli/linux64 -O monero-cli.tar.bz2

# v0.18.5.4
wget --show-progress https://downloads.getmonero.org/cli/monero-linux-x64-v0.18.5.4.tar.bz2 -O monero-cli.tar.bz2

tar -xf monero-cli.tar.bz2

for DIR in "${TARGET_DIRS[@]}"; do
    cp monero-x86_64-linux-gnu-*/* "$DIR/"
done
cd ..


########################################
# Electrum CLI (Bitcoin)
########################################
echo "=== Electrum CLI ==="
mkdir electrum && cd electrum

wget https://download.electrum.org/4.8.4/electrum-4.8.4-x86_64.AppImage -O electrum
chmod +x electrum

# Copy to both HotWalletOS and ColdWalletOS
for DIR in "${TARGET_DIRS[@]}"; do
    cp electrum "$DIR/electrum"
done

cd ..

########################################
# Ethereum (Go-Ethereum / Geth)
########################################

echo "=== Ethereum (Geth) ==="
mkdir ethereum && cd ethereum

wget --show-progress https://gethstore.blob.core.windows.net/builds/geth-linux-amd64-1.17.10-1df30b18.tar.gz -O geth.tar.gz
tar -xf geth.tar.gz

for DIR in "${TARGET_DIRS[@]}"; do
    cp geth-linux-amd64-*/geth "$DIR/"
done

cd ..


########################################
# BasicSwap DEX Source (For XMR <-> BTC)
########################################
echo "=== BasicSwap DEX Source ==="
mkdir basicswap-source && cd basicswap-source

# Clone the official repository so it's baked into HotWalletOS for manual setup later
git clone https://github.com/basicswap/basicswap.git

# Bundle it into the HotWalletOS binaries path (or a dedicated opt directory)
mkdir -p "${TARGET_DIRS[0]}/basicswap"
cp -r basicswap/* "${TARGET_DIRS[0]}/basicswap/"

cd ..




########################################
# Cleanup
########################################
echo "=== Cleaning up build directory ==="
rm -rf "$BUILD"

echo "=== DONE ==="