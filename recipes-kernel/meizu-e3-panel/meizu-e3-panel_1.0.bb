SUMMARY = "Meizu E3 39pin MIPI-DSI panel (display + touch + backlight) for Radxa Dragon Q6A"
DESCRIPTION = "魅族 E3 MIPI-DSI 屏在 QCS6490(mainline drm/msm) 上的适配：三块 OOT \
内核模块（panel_meizu_e3 屏驱动 / sec_ts 触摸 / sgm37604a 背光）+ 设备树叠加 \
meizu-e3-panel.dtbo（经 linux-qcom-mergedtb 合进 combined-dtb.dtb）。"

LICENSE = "GPL-2.0-only"
LIC_FILES_CHKSUM = "file://${COMMON_LICENSE_DIR}/GPL-2.0-only;md5=801f80980d171dd6425610833a22dbe6"

# 仅适用于 Radxa Dragon Q6A；.dtso 接线按该板原理图，不可用于其他机器。
COMPATIBLE_MACHINE = "qcs6490-radxa-dragon-q6a"

# module: 编 OOT 内核模块并拆出 kernel-module-* 包，${PN} 自动元包 RDEPENDS 三模块
# deploy: 把 dtbo 投到 DEPLOY_DIR_IMAGE/tech_dtbs/ 供 mergedtb 取用
inherit module deploy

# dtbo 编译需要 dtc（-@ 生成 __symbols__，供 fdtoverlay 解析 base 树 label）
DEPENDS += "dtc-native"

SRC_URI = " \
    file://Makefile \
    file://panel_meizu_e3 \
    file://sec_ts \
    file://sgm37604a \
    file://qcom-qcs6490-radxa-dragon-q6a-meizu-e3-panel.dtso \
"

S = "${WORKDIR}"

DTSO = "qcom-qcs6490-radxa-dragon-q6a-meizu-e3-panel.dtso"
DTBO = "meizu-e3-panel.dtbo"

# inherit module 已建好三模块（顶层 Kbuild 递归子目录）；此处追加把 .dtso
# 经 cpp 预处理 + dtc 编成 dtbo。cpp 在 HOSTTOOLS 中；dt-bindings 头来自
# 内核源 staging 的 include/。
do_compile:append() {
    cpp -nostdinc -undef -D__DTS__ -x assembler-with-cpp \
        -I "${STAGING_KERNEL_DIR}/include" \
        "${WORKDIR}/${DTSO}" -o "${B}/meizu-e3-panel.pp.dts"
    "${STAGING_BINDIR_NATIVE}/dtc" -@ -I dts -O dtb \
        -o "${B}/${DTBO}" "${B}/meizu-e3-panel.pp.dts"
}

do_deploy() {
    install -d "${DEPLOYDIR}/tech_dtbs"
    install -m 0644 "${B}/${DTBO}" "${DEPLOYDIR}/tech_dtbs/"
}
addtask do_deploy after do_install before do_build
