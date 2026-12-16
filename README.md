# 絕伊甸模擬器｜台灣繁中版 by 問薪吾潰@鳳凰

以 WCGH 的 FRU Sim v1.8.0 Windows 版為基礎。六個關卡使用台灣繁體中文。這次更新加入時間結晶的ぬけまる、MMW 和 Y 字擊退，並保留 P3 啟示的安區基準與繁中版場標。

**[下載 Windows 完整版](https://github.com/jerrysimon/FRU-Sim-zh-TW/releases/latest/download/FRU-Sim-1.8.0-zh-TW-Windows.zip)**。解壓縮後，執行資料夾內的 `fru-sim.exe`。

## 台服野團預設

第一次開啟此版時，以下五項會套用新預設一次。之後會記住你的選擇。原有鍵位、自訂場標與其他設定保留。要套用修改後的打法，請關閉齒輪選單並按「重設」。

| 關卡 | 預設打法 |
| --- | --- |
| P2 光之失控 | Mana(台服野團) |
| P3 時間壓縮‧絕 | Grey-9(台服野團) |
| P3 啟示 | 安區基準(台服野團) |
| P4 光與暗的龍詩 | Mana(台服野團) |
| P4 時間結晶 | ぬけまる(台服野團) |

## 練習 P4 時間結晶

選「ぬけまる(台服野團)」可練紅冰疾跑、搶號踩白圈、Y 字回返和防擊退。紅冰、紅風各自比較順位，預設 H1 最前、H2 最後。MMW 則把 H2 排在第二，藍色依分攤、水、冰、噴發固定編為 1～4。兩種新打法會分別記住紅色順位、Y 字擊退與分攤設定。

- **藍色**預設隨機分配 1～4。改選手動搶號後，按 **5** 或點「攻擊我」。漏按會記一次失敗並補號。從東到西依序踩東、東南、西南、西的白圈。
- **Y 字擊退**預設開啟。面向第二道光波的來源擺回返點，碎靈一擊後手動按防擊退（預設 **2**）。觀戰與電腦隊友會自動操作。Y 字模式假設盾和減傷足夠。
- [完整操作與攻略來源](使用說明.md) · [ぬけまる的 P4 影片](https://www.youtube.com/watch?v=nX2kfaMnCiU&t=718s) · [弐式巨集](https://nishi-ffxiv.notion.site/3225013ee28f80e4a3e9fec4e22d98de) · [etnAtker 的 MMW 和 Y Knockback 版本](https://github.com/etnAtker/FRU-Sim/releases)

## 練習 P3 啟示

1. 從右上角選「啟示」，按齒輪開啟設定。
2. 在「起始站位／打法」選「安區基準(台服野團)」。模擬器會套用「繁中版場標」。
3. 關閉設定，選擇職責後按「重設」。開啟「觀戰模式」可觀看八人的跑位。

散開時依第一輪安全區的標色分組。坦補組走紅紫側，輸出組走黃藍側。四種起點各有順、逆時針兩種圖樣，這八種圖樣均已使用觀戰模式驗證。[使用說明](使用說明.md) · [詞彙表](GLOSSARY.md) · [弐式 P3 攻略](https://nishi-ffxiv.notion.site/P3-3405013ee28f805e8d18da2b0e24225a?pvs=21) · [ぬけまる影片的安區基準](https://www.youtube.com/watch?v=4gWtS7GWiFQ&t=801s)

## 從原版重建

需要 Python 3.11 以上版本，以及原作者 v1.8 發行頁的 Windows 檔案 `fru-sim-1.8.0.zip`。[WCGH 原版發行頁](https://github.com/WCGH/FRU-Sim/releases/tag/v1.8)

```powershell
python build.py .\fru-sim-1.8.0.zip
```

執行 `dist/FRU-Sim/fru-sim.exe` 啟動。建置程式會檢查上游 ZIP 的 SHA-256，並將 `patch/` 中的跑位腳本、場標與繁中詞庫寫入資源包。

v1.8.0-zh-TW.2 的 `fru-sim.pck` SHA-256 為 `863e5f03d31892ebc733a083c4fae4ce082a055fa9d1b288cdfbe0e5f2e54965`。

## 驗證時間結晶

在 Windows 執行以下指令可用獨立暫存設定測試升級、切換打法、手動搶號、防擊退，以及四種打法的 64 組方向和擊退組合。省略 `--full` 可只跑ぬけまる預設的八組方向。測試腳本只加進暫存副本。

```powershell
python tests/verify.py .\fru-sim-1.8.0.zip --full
```
