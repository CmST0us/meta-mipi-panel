# 把面板 dtbo 登记进 mergedtb 的合并列表 KERNEL_TECH_DTBOS[<machine>]。
#
# 为什么用 bbappend + anonymous python（而非在 layer.conf 写）：
#   · KERNEL_TECH_DTBOS 是 varflag，bitbake ConfHandler 不支持
#     `KERNEL_TECH_DTBOS[<machine>]:append = ...`（解析失败）；
#   · 普通赋值又会被机器配置后解析的硬 "=" 覆盖（layer.conf 在 machine 之前）。
# recipe 解析发生在所有 conf（含 machine）之后，此处 d 已含机器配置设好的
# varflag 值，读出来追加我们的 dtbo 即 parse 顺序安全、不丢机器原有 dtbo。
#
# 仅对 Q6A 机器生效；dtbo 文件由本层 meizu-e3-panel 配方 do_deploy 投到
# DEPLOY_DIR_IMAGE/tech_dtbs/，其 do_deploy 已由 KERNEL_TECH_DTBO_PROVIDERS
# 追加（见 conf/layer.conf）纳入 mergedtb 的 do_configure 依赖。

python () {
    machine = "qcs6490-radxa-dragon-q6a"
    if d.getVar("MACHINE") != machine:
        return
    cur = (d.getVarFlag("KERNEL_TECH_DTBOS", machine) or "").split()
    if "meizu-e3-panel.dtbo" not in cur:
        cur.append("meizu-e3-panel.dtbo")
        d.setVarFlag("KERNEL_TECH_DTBOS", machine, " ".join(cur))
}
