# meizu-e3-panel 顶层 Makefile —— 一次构建魅族 E3 屏的三块 OOT 模块。
#
# 双用设计（同 poky meta-skeleton/hello-mod）：
#  - obj-m 行：当内核以 `make -C <内核> M=<本目录>` 包含本文件时，kbuild
#    据此递归进三个子目录，分别读各自 Makefile 的 obj-m/*-objs/ccflags-y
#    （子 Makefile 的 all:/clean:/KSRC 等仅供单独 make 用，递归时被忽略）。
#  - all:/modules_install: 目标：Yocto module.bbclass 在本目录直接 `make`
#    （默认目标 all）/ `make modules_install`，由这两个目标转身去内核树构建。
#
#   panel_meizu_e3  —— mainline drm_panel 风格 OOT 屏驱动（meizu,e3-panel）
#   sec_ts          —— 三星 SEC 触摸驱动（固件 .i 已 #include 进 .ko）
#   sgm37604a       —— SGM37604A I2C 背光驱动

obj-m += panel_meizu_e3/
obj-m += sec_ts/
obj-m += sgm37604a/

SRC := $(shell pwd)

all:
	$(MAKE) -C $(KERNEL_SRC) M=$(SRC)

modules_install:
	$(MAKE) -C $(KERNEL_SRC) M=$(SRC) modules_install

clean:
	$(MAKE) -C $(KERNEL_SRC) M=$(SRC) clean
