# SPDX-License-Identifier: MIT
DTC ?= dtc
CPP ?= cpp
B   ?= build
CPPFLAGS := -nostdinc -undef -D__DTS__ -x assembler-with-cpp -Iinclude -Idts

.PHONY: all verify clean

all: $(B)/O1_basic.dtb $(B)/o2s_phone_overlay.dtbo

$(B)/O1_basic.dtb:
	@mkdir -p $(B)
	$(CPP) $(CPPFLAGS) dts/soc/O1_basic.dts -o $@.pp
	$(DTC) -q -@ -I dts -O dtb -o $@ $@.pp 2>$@.dtc.log

$(B)/o2s_phone_overlay.dtbo:
	@mkdir -p $(B)
	$(CPP) $(CPPFLAGS) dts/overlay/product/phone/phone_o2s/o2s_phone_overlay.dtso -o $@.pp
	$(DTC) -q -@ -I dts -O dtb -o $@ $@.pp 2>$@.dtc.log

verify: all
	python3 -B scripts/check_hygiene.py
	@test -s $(B)/O1_basic.dtb && test -s $(B)/o2s_phone_overlay.dtbo
	@echo "OS2_6_6_30_OSS_DT_VERIFY=PASS"

clean:
	python3 -B -c "import pathlib, shutil; p=pathlib.Path('$(B)'); shutil.rmtree(p) if p.exists() else None"
