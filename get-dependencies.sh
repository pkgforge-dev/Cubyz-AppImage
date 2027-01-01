#!/bin/sh

set -eu

ARCH=$(uname -m)

echo "Installing package dependencies..."
echo "---------------------------------------------------------------"
# pacman -Syu --noconfirm PACKAGESHERE

echo "Installing debloated packages..."
echo "---------------------------------------------------------------"
get-debloated-pkgs --add-common --prefer-nano ! gtk ! qt

# Comment this out if you need an AUR package
#make-aur-package PACKAGENAME

# If the application needs to be manually built that has to be done down here
echo "Building Cubyz..."
echo "---------------------------------------------------------------"
git clone https://github.com/PixelGuys/Cubyz.git ./Cubyz && (
	cd ./Cubyz

	git fetch --tags origin
	TAG=$(git tag --sort=-v:refname | grep -vi 'rc\|alpha\|beta' | head -1)
	git checkout "$TAG"
	VERSION="${TAG#v}"
	echo "$VERSION" > ~/version

	ZIG_VERSION=$(awk -F'"' '/minimum_zig_version/{print $2; exit}' ./build.zig.zon)
	ZIG_DIR="zig-$ARCH-linux-$ZIG_VERSION"
	wget "https://ziglang.org/download/$ZIG_VERSION/$ZIG_DIR.tar.xz" -O "/tmp/$ZIG_DIR.tar.xz"
	tar -xJf "/tmp/$ZIG_DIR.tar.xz" -C /tmp
	export PATH="/tmp/$ZIG_DIR:$PATH"

	zig build \
		-Doptimize=ReleaseFast \
		-Drelease=true         \
		-Dcpu=baseline         \
		-Dversion="$VERSION"

	mkdir -p /opt/cubyz

	cp -v ./zig-out/bin/Cubyz /opt/cubyz/
	chmod +x /opt/cubyz/Cubyz
	cp -rv ./assets /opt/cubyz/
	cp -v ./launchConfig.zon /opt/cubyz/
	cp -v ./assets/cubyz/logo.png ../AppDir/cubyz.png
)

# if you also have to make nightly releases check for DEVEL_RELEASE = 1
#
# if [ "${DEVEL_RELEASE-}" = 1 ]; then
# 	nightly build steps
# else
# 	regular build steps
# fi
