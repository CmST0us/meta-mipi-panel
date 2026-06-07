# 把【被选中】的面板 dtbo 登记进 mergedtb 的合并列表 KERNEL_TECH_DTBOS[<machine>]。
#
# 泛化、由「选择」驱动：本 bbappend 不写死任何具体屏名，而是读取由各屏 kas
# 选择片段（如 meizu-e3-panel.yml）填入的 MIPI_PANEL_DTBOS 列表，逐个并入当前
# 机器的 KERNEL_TECH_DTBOS。未选任何屏时该列表为空 → 本 bbappend 是 no-op，
# 不改动机器原有的 dtbo 合并列表。
#
# 为什么用 bbappend + anonymous python（而非在 conf 里写）：
#   · KERNEL_TECH_DTBOS 是 varflag，bitbake ConfHandler 不支持
#     `KERNEL_TECH_DTBOS[<machine>]:append = ...`（解析失败）；
#   · 普通赋值又会被机器配置后解析的硬 "=" 覆盖（conf 在 machine 之前）。
# recipe 解析发生在所有 conf（含 machine、含片段写入 local.conf 的
# MIPI_PANEL_DTBOS）之后，此处 d 已含机器设好的 varflag 值与片段的选择，
# 读出来追加即 parse 顺序安全、不丢机器原有 dtbo。
#
# 配套：被选中屏的配方 do_deploy 把 dtbo 投到 DEPLOY_DIR_IMAGE/tech_dtbs/，
# 并由片段把该配方加进 KERNEL_TECH_DTBO_PROVIDERS，纳入 mergedtb 的 do_configure 依赖。

python () {
    machine = d.getVar("MACHINE")
    panel_dtbos = (d.getVar("MIPI_PANEL_DTBOS") or "").split()
    if not panel_dtbos:
        return
    cur = (d.getVarFlag("KERNEL_TECH_DTBOS", machine) or "").split()
    for dtbo in panel_dtbos:
        if dtbo not in cur:
            cur.append(dtbo)
    d.setVarFlag("KERNEL_TECH_DTBOS", machine, " ".join(cur))
}
