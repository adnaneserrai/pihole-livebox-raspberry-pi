# 2. System on the SD card

## Tool used

**Raspberry Pi Imager** (version 2.x), on Windows.

## Chosen settings

| Setting | Value |
|---|---|
| Device | Raspberry Pi 3 |
| OS | Raspberry Pi OS (64-bit), Lite edition for a headless setup |
| Storage | The SD card |
| Hostname | `adsblocker` |
| User | Any name, with a password |
| Wi-Fi | Name and password of the 2.4 GHz network |
| Remote access | **SSH enabled** |

## Errors encountered

### "Verifying write failed. Contents of SD card is different from what was written to it."

Writing succeeds, but reading back returns something else.

| Possible cause | What to try |
|---|---|
| Faulty or fake card | Test it (see below) |
| Flaky SD reader or USB port | Try another port or another reader |
| SD card lock switch | Check that it is in the unlocked position |

### "Error writing to storage device during preparing storage device"

Imager cannot even start writing to the card.
Same family of causes. It points to a hardware problem or an unreadable partition table.

## Cleaning the card with `diskpart`

Open a command prompt **as administrator**.

```text
diskpart
list disk
select disk X
clean
exit
```

Replace `X` with the disk number of the card (about 14 GB).

> **Warning.** A wrong number erases another disk. Never pick disk 0 (the computer's own disk).

After `clean`, write the image again with Imager.

## Testing the card

1. Start **H2testw**.
2. Select the card and test the whole space.
3. Wait until it finishes.

| Result | Meaning |
|---|---|
| Errors | Faulty or fake card: replace it |
| No error | Problem with the reader or the port |

## What not to do

- Do not format the card in Windows before using Imager. Imager rewrites everything.
- Do not reuse a card that fails the test.

## Checking that the write succeeded

In File Explorer, the card should be named **bootfs** and contain, among others, `cmdline.txt`, `config.txt` and a kernel.
An empty card or an unnamed FAT32 volume means the image was not written.

Windows **Disk Management** shows the state:

| What you see | Meaning |
|---|---|
| A **bootfs** partition | Write succeeded |
| A single empty 14 GB FAT32 partition | No image |
| Unallocated or RAW | Empty or corrupted card |
