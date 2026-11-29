# SPDX-License-Identifier: MIT
export PYTHONDONTWRITEBYTECODE := 1

ROOT  := $(abspath $(dir $(lastword $(MAKEFILE_LIST))))
B     := $(ROOT)/build
BVER  ?= 6.18.21-os4.0.5.0
DTC   ?= dtc
B_VERS := 6.18.21-os4.0.0.19 6.18.21-os4.0.4.0 6.18.21-os4.0.5.0

B_BASES := $(foreach v,$(B_VERS),$(B)/b/$(v)/base.dtb)
B_DTBO_SRCS := $(foreach v,$(B_VERS),$(sort $(wildcard $(ROOT)/dts-reconstructed/$(v)/dtbo/*.dts)))
B_DTBOS := $(patsubst $(ROOT)/dts-reconstructed/%.dts,$(B)/b/%.dtbo,$(B_DTBO_SRCS))
B_O2S_LINKS := $(foreach v,$(B_VERS),$(B)/b/$(v)/o2s_phone_overlay.dtbo)
B_TARGETS := $(B_BASES) $(B_DTBOS) $(B_O2S_LINKS)

.PHONY: all b dtboimg verify clean

all: b

b: $(B_TARGETS)

$(B)/b/%/base.dtb: $(ROOT)/dts-reconstructed/%/base.dts
	@mkdir -p $(@D)
	$(DTC) -q -@ -I dts -O dtb -o $@ $< 2>$@.dtc.log

$(B)/b/%.dtbo: $(ROOT)/dts-reconstructed/%.dts
	@mkdir -p $(@D)
	$(DTC) -q -@ -I dts -O dtb -o $@ $< 2>$@.dtc.log

$(B)/b/%/o2s_phone_overlay.dtbo: $(B)/b/%/dtbo/entry05_id090f0000_rev0.dtbo
	@mkdir -p $(@D)
	ln -sfn dtbo/entry05_id090f0000_rev0.dtbo $@

dtboimg: b
	@mkdir -p $(B)
	python3 -B $(ROOT)/tools/mkdtboimg.py --out $(B)/dtbo-$(BVER).img \
	  $(foreach f,$(sort $(wildcard $(B)/b/$(BVER)/dtbo/*.dtbo)),--entry $(f))

verify: dtboimg
	python3 -B $(ROOT)/scripts/check_hygiene.py
	@test -s $(B)/b/$(BVER)/base.dtb && test -s $(B)/dtbo-$(BVER).img
	python3 -B -c 'import glob; p=sorted(glob.glob("patches/**/*.patch", recursive=True)); assert len(p)>=6; [(_ for _ in ()).throw(AssertionError(f)) for f in p if "--- a/" not in open(f).read()]'
	bash -n scripts/build-kernel.sh scripts/build-extmod.sh anykernel3/anykernel.sh anykernel3/scripts/dijun_ak3_boot_guard.sh
	@echo "DT_VERIFY_PASS bver=$(BVER) dtbo_bytes=$$(wc -c < $(B)/dtbo-$(BVER).img)"

clean:
	python3 -B -c "import pathlib, shutil; p=pathlib.Path('$(B)'); shutil.rmtree(p) if p.exists() else None"
