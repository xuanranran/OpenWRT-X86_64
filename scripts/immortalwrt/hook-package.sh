#!/bin/bash
# Set to local prepare

mirror="https://raw.githubusercontent.com/sbwml/r4s_build_script/refs/heads/master"
github="github.com"
gitea="git.cooluc.com"

# autocore
rm -rf package/emortal/autocore
git clone https://github.com/xuanranran/autocore-arm -b openwrt-25.12 package/emortal/autocore

# default settings
rm -rf package/emortal/default-settings
git clone https://github.com/xuanranran/default-settings -b openwrt-25.12 package/emortal/default-settings

# Device Access
if [ ! -f customfeeds/lovepackages/luci-app-device-access/Makefile ]; then
    git clone --depth=1 https://github.com/xuanranran/luci-app-device-access customfeeds/lovepackages/luci-app-device-access || exit 1
fi

# custom packages
rm -rf customfeeds/luci/applications/{luci-app-filebrowser,luci-app-argon-config}
rm -rf customfeeds/luci/themes/luci-theme-argon
rm -rf customfeeds/packages/net/shadowsocks-libev

rm -rf customfeeds/packages/net/{*alist,chinadns-ng,dns2socks,dns2tcp,lucky,sing-box}

# Update golang
rm -rf customfeeds/packages/lang/golang
git clone https://github.com/sbwml/packages_lang_golang customfeeds/packages/lang/golang

# node - prebuilt Node 24 (nxhack), falling back to Node 22 (ImmortalWrt)
rm -rf customfeeds/packages/lang/node/node
node_mirror="https://raw.githubusercontent.com/xuanranran/feeds_packages_lang_node_node/refs/heads/main"
mkdir -p customfeeds/packages/lang/node/node/scripts
curl -fsSL "$node_mirror/Makefile" > customfeeds/packages/lang/node/node/Makefile
curl -fsSL "$node_mirror/scripts/resolve.py" > customfeeds/packages/lang/node/node/scripts/resolve.py

# PCRE2 10.50 uses a parameter named after the terminfo newline macro.
install -m 0644 "$GITHUB_WORKSPACE/data/patches/zsh/020-pcre2-undef-newline.patch" \
    customfeeds/packages/utils/zsh/patches/ || exit 1

# Docker
rm -rf customfeeds/luci/applications/luci-app-dockerman
git clone https://github.com/sbwml/luci-app-dockerman -b openwrt-25.12 customfeeds/luci/applications/luci-app-dockerman
rm -rf customfeeds/packages/utils/{docker,dockerd,containerd,runc}
git clone https://github.com/sbwml/packages_utils_docker customfeeds/packages/utils/docker
git clone https://github.com/sbwml/packages_utils_dockerd customfeeds/packages/utils/dockerd
git clone https://github.com/sbwml/packages_utils_containerd customfeeds/packages/utils/containerd
# Keep the urfave CLI resources required by go:embed in the Go build directory.
sed -i '/^MAKE_PATH:=/i GO_PKG_INSTALL_EXTRA += vendor/github.com/urfave/cli/v3/autocomplete/ vendor/github.com/urfave/cli-docs/v3/.*[.]gotmpl' customfeeds/packages/utils/containerd/Makefile
git clone https://github.com/sbwml/packages_utils_runc customfeeds/packages/utils/runc

# samba4 - bump version
# rm -rf customfeeds/packages/net/samba4
# git clone https://github.com/sbwml/feeds_packages_net_samba4 customfeeds/packages/net/samba4
# enable multi-channel
sed -i '/workgroup/a \\n\t## enable multi-channel' customfeeds/packages/net/samba4/files/smb.conf.template
sed -i '/enable multi-channel/a \\tserver multi channel support = yes' customfeeds/packages/net/samba4/files/smb.conf.template
# default config
sed -i 's/#aio read size = 0/aio read size = 0/g' customfeeds/packages/net/samba4/files/smb.conf.template
sed -i 's/#aio write size = 0/aio write size = 0/g' customfeeds/packages/net/samba4/files/smb.conf.template
sed -i 's/invalid users = root/#invalid users = root/g' customfeeds/packages/net/samba4/files/smb.conf.template
sed -i 's/bind interfaces only = yes/bind interfaces only = no/g' customfeeds/packages/net/samba4/files/smb.conf.template
sed -i 's/#create mask/create mask/g' customfeeds/packages/net/samba4/files/smb.conf.template
sed -i 's/#directory mask/directory mask/g' customfeeds/packages/net/samba4/files/smb.conf.template
sed -i 's/0666/0644/g;s/0744/0755/g;s/0777/0755/g' customfeeds/luci/applications/luci-app-samba4/htdocs/luci-static/resources/view/samba4.js
sed -i 's/0666/0644/g;s/0777/0755/g' customfeeds/packages/net/samba4/files/samba.config
sed -i 's/0666/0644/g;s/0777/0755/g' customfeeds/packages/net/samba4/files/smb.conf.template

# xdp-tools
rm -rf package/network/utils/xdp-tools
git clone --depth 1 https://github.com/sbwml/package_network_utils_xdp-tools package/network/utils/xdp-tools

# clang
# netatop
sed -i 's/$(MAKE)/$(KERNEL_MAKE)/g' customfeeds/packages/admin/netatop/Makefile
curl -s $mirror/openwrt/patch/packages-patches/clang/netatop/900-fix-build-with-clang.patch > customfeeds/packages/admin/netatop/patches/900-fix-build-with-clang.patch
# dmx_usb_module
if ! bash "$GITHUB_WORKSPACE/scripts/clone-cooluc.sh" \
    "https://$gitea/sbwml/feeds_packages_libs_dmx_usb_module" \
    "https://$github/gitbruc/feeds_packages_libs_dmx_usb_module" customfeeds/packages/libs/dmx_usb_module; then
    exit 1
fi
# macremapper
# curl -s https://raw.githubusercontent.com/xuanranran/r4s_build_script/refs/heads/6.6/openwrt/patch/packages-patches/clang/macremapper/100-macremapper-fix-clang-build.patch | patch -p1
# coova-chilli module
rm -rf customfeeds/packages/net/coova-chilli
git clone https://$github/sbwml/kmod_packages_net_coova-chilli customfeeds/packages/net/coova-chilli

# nat46
mkdir -p package/kernel/nat46/patches
curl -s $mirror/openwrt/patch/packages-patches/nat46/102-fix-build-with-kernel-6.18.patch > package/kernel/nat46/patches/102-fix-build-with-kernel-6.18.patch

# rtpengine
curl -s $mirror/openwrt/patch/packages-patches/rtpengine/901-fix-build-for-linux-6.18.patch > customfeeds/telephony/net/rtpengine/patches/901-fix-build-for-linux-6.18.patch

# usb-serial-xr_usb_serial_common: remove package
# Now that we have packaged the upstream driver[1] and only board[2] that
# includes it by default has been switched to it, remove this out-of-tree
# driver that is broken on 6.12 anyway.
rm -rf customfeeds/packages/libs/xr_usb_serial_common

# v4l2loopback
rm -rf customfeeds/packages/kernel/v4l2loopback
mkdir -p customfeeds/packages/kernel/v4l2loopback
curl -s $mirror/openwrt/patch/packages-patches/v4l2loopback/Makefile > customfeeds/packages/kernel/v4l2loopback/Makefile

# telephony
pushd customfeeds/telephony
  # dahdi-linux
  rm -rf libs/dahdi-linux
  git clone https://$github/sbwml/feeds_telephony_libs_dahdi-linux libs/dahdi-linux -b v6.18
popd

# boots
sed -i 's|^PKG_SOURCE_URL:=.*|PKG_SOURCE_URL:=@SF/$(PKG_NAME)/$(PKG_NAME)/$(PKG_VERSION)|g' customfeeds/packages/libs/boost/Makefile

# fix gcc-15.0.1 gnu17

# xl2tpd
sed -i '/ifneq (0,0)/i TARGET_CFLAGS += -std=gnu17\n' customfeeds/packages/net/xl2tpd/Makefile

# fix gcc-16.1.0
# elfutils lto
curl -s $mirror/openwrt/patch/packages-patches_gcc16/elfutils/900-fix-gcc16-null-dereference-with-lto.patch > package/libs/elfutils/patches/900-fix-gcc16-null-dereference-with-lto.patch
# bash
sed -i "/PKG_INSTALL:=/i\PKG_BUILD_FLAGS:=no-lto" customfeeds/packages/utils/bash/Makefile
# quectel-cm
mkdir -p customfeeds/packages/net/quectel-cm/patches
cp -f $GITHUB_WORKSPACE/data/patches/quectel-cm/030-gcc16.patch customfeeds/packages/net/quectel-cm/patches/030-gcc16.patch

sed -i '/^CONFIG_FAILOVER=y$/a CONFIG_SHORTCUT_FE=y' target/linux/x86/64/config-6.18

# Preserve ImmortalWrt fullcone patches; hook-base.sh adds BCM support.

# 修改开源站地址 (按内容删除国内镜像, 避免行号漂移破坏 JSON)
sed -i '\#mirror.iscas.ac.cn/kernel.org#d; \#mirrors.ustc.edu.cn/kernel.org#d; \#mirror.nju.edu.cn/kernel.org#d; \#mirrors.ustc.edu.cn/gnome#d; \#mirror.nju.edu.cn/gnome#d' scripts/projectsmirrors.json

# Prefer the official kernel.org CDN; keep the edge mirror and other fallbacks
sed -i '/"@KERNEL": \[/,/]/ {
  \#"https://mirrors.edge.kernel.org/pub"#d
  s#"https://cdn.kernel.org/pub"#"https://cdn.kernel.org/pub",\n\t\t"https://mirrors.edge.kernel.org/pub"#
}' scripts/projectsmirrors.json

# Prefer the official Samba source; keep other mirrors as fallbacks
samba_makefile="customfeeds/packages/net/samba4/Makefile"
if [ -f "$samba_makefile" ]; then
  sed -i '\#https://download.samba.org/pub/samba/stable/#d; \#https://www.nic.funet.fi/index/samba/pub/samba/stable/#s/[[:space:]]*\\$//; /^PKG_SOURCE_URL:= \\/a\        https://download.samba.org/pub/samba/stable/ \\' "$samba_makefile"
fi

# Authenticate both private source and its version-pinned native Release.
# Preload dl so later make download/compile needs no token or public repository.
# Optional for forks: missing credentials or failed preparation must not fail firmware builds.
if ! python3 "$(dirname "${BASH_SOURCE[0]}")/preset-cnspeedtest.py" x86_64; then
  # Exclude any old checkout from package scanning: keeping it here could make
  # make download fail later on an unavailable private Release. Preserve it outside package/.
  if [ -e package/community/openwrt-cnspeedtest ] || [ -L package/community/openwrt-cnspeedtest ]; then
    cnspeedtest_skip_dir="$(mktemp -d .cnspeedtest-skipped.XXXXXX)" || exit 1
    mv -- package/community/openwrt-cnspeedtest "$cnspeedtest_skip_dir/" || exit 1
    echo "Previous cnspeedtest checkout preserved in $cnspeedtest_skip_dir/"
    unset cnspeedtest_skip_dir
  fi
  echo "::warning::Skipping optional cnspeedtest packages: source/core preparation failed or CNSPEEDTEST_TOKEN is unavailable. Continuing firmware build."
fi
