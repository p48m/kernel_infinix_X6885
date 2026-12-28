# Prebuilt Kernel Tree for Infinix Hot 60 Pro (`X6885-OP`)

Stock MediaTek MT6789 (Helio G200) GKI kernel artifacts from
`X6885-16.3.0.155SP15(OP006PF001AZ)`:
- **Kernel:** `6.12.38-android16-5-gb575a0b6e647-ab14355190-4k`
- **Header version:** v4 (`BOARD_KERNEL_PAGESIZE=4096`)
- **`dtbo.img`:** `backlight` `led-mode=4`, `max-brightness=5119`

| File | Size | SHA-256 |
| --- | ---: | --- |
| `boot.img` | `67,108,864 B` | `d5fb64f0386b0e6c283e87f73ce7a286e61d0c06bb781c551e19e91a8f8452a5` |
| `vendor_boot.img` | `67,108,864 B` | `4bc08956491c98486005aa5022b63c9679c2512deb00afb050c9fecd5266ce87` |
| `dtbo.img` | `8,388,608 B` | `3c15d877ab6cbd2597eae7813c8365c58f23933b406a1e38ff9b00ac68a6e09a` |
| `vbmeta.img` | `12,288 B` | `9d165898036d655a8319be3f925a4ab5fe0120ee8a8ea1a3f0f42251a0af2890` |
| `vbmeta_system.img` | `4,096 B` | `24ef4de697305fb78d8fee606f7e6c588721b8b6071fa3e342ac468c53d1c227` |
| `vbmeta_vendor.img` | `4,096 B` | `5884e8449d2ee4046821eb28e671390b6b9b4d7e3cce68f86a749ed946e73d85` |

Binary `.img` files are excluded from Git. Copy and verify them from a stock dump with:
```bash
./extract-kernel.sh /path/to/155SP15_dump
# or include vbmeta*:
./extract-kernel.sh /path/to/155SP15_dump --with-vbmeta
```

## NFC Requirements for Custom Kernels

X6885-OP uses an **SL6567 (`slm`)** NFC controller exposed at `/dev/pn553`
(`i2c-3` / `11015000.i2c`, addr `0x28`) and driven by stock
`android.hardware.nfc2-service.nxp_w` + `nfc_nci_nxp_snxxx_v2_w.so`
(`libnfc-slm_567.conf` + `firmware_slm_567.bin`). No NFC `.ko` lives in
`vendor_dlkm_a`; the kernel dependencies are:

- **`odm_dlkm_a/lib/modules/nfc_i2c.ko`** (`59,000 B`, out-of-tree DDK
  `drivers/nfc/pn560/{i2c_drv,common}.c`, `alias=of:N*T*Cnxp,pn544`,
  `depends=` empty, creates `/dev/pn553`, class `nxpnfc`):
  `vermagic=6.12.38-android16-5-gcc51d883045d-4k SMP preempt mod_unload modversions aarch64`
  (62 `__versions` symbol CRCs, including `mem_alloc_profiling_key`,
  `kmalloc_caches`, `__kmalloc_cache_noprof`, `timer_delete`, `init_timer_key`,
  `usleep_range_state`, `of_get_named_gpio`, `gpiod_direction_output_raw`,
  `gpiod_to_irq`, `i2c_transfer_buffer_flags`, `request_threaded_irq`,
  `irq_set_irq_wake`, `device_wakeup_enable`, `cdev_add`,
  `i2c_register_driver`, `__dynamic_pr_debug`).
- **`system_dlkm_a/lib/modules/nfc.ko`** (`211,554 B`, in-tree GKI,
  `depends=rfkill`, `alias=net-pf-39`, 129 CRCs — AF_NFC/LLCP core; not
  imported by `nfc_i2c.ko`).
- **`dtbo.img` (entry 0)**: `/fragment@9/__overlay__/nfc_nxp@28`
  (`compatible="nxp,pn544"`, `reg=<0x28>`, `nxp,pn544-irq`, `nxp,pn544-ven`,
  `nxp,pn544-fw-dwnld`).
- **`vendor_boot.img` (v4)**: `/soc/i2c@11015000`
  (`compatible="mediatek,mt6983-i2c"`),
  `/soc/pwrap@10026000/mt6366/mt6366-clkbuf/XO-NFC` (`xo-id=2`), plus
  `ramdisk[0]` `modules.alias` (`nxp,pn544 nfc_i2c`).

In-tree `CONFIG_NFC*` drivers do **not** replace `nfc_i2c.ko`. Custom kernels
must either:

1. **Recommended (GKI ABI-preserving):** Build from `android16-6.12`
   (`6.12.38-android16-5` KMI, `gki_defconfig`, `CONFIG_MODVERSIONS=y`,
   `CONFIG_MEM_ALLOC_PROFILING=y`, `CONFIG_DYNAMIC_DEBUG=y`, `CONFIG_I2C=y`,
   `CONFIG_GPIOLIB=y`, `CONFIG_OF_GPIO=y`, `CONFIG_PM_SLEEP=y`,
   `CONFIG_MODULES=y`, `CONFIG_MODULE_UNLOAD=y`, `CONFIG_NFC=m`,
   `CONFIG_RFKILL=m`), keep exact CRCs for all 62 `nfc_i2c.ko` symbols, and
   keep stock `vendor_boot.img` + `dtbo.img`.
2. **Non-KMI / newer `6.12.x` kernel:** Rebuild and ship matching
   `system_dlkm_a` (`nfc.ko` + `rfkill.ko` or built-in) **and** rebuild
   `nfc_i2c.ko` (`pn560` DDK `nxp,pn544` -> `/dev/pn553`) in `odm_dlkm_a`
   (or built-in), while preserving `nfc_nxp@28`, `i2c@11015000`, and `XO-NFC`.

To diagnose NFC failure on a custom kernel boot:
```bash
adb shell "dmesg | grep -iE 'nfc|pn544|pn553|disagrees about version'; ls -la /dev/pn553"
```

