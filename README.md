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
