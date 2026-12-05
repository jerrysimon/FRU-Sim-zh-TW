# 絕伊甸模擬器｜台灣繁中版

這是 WCGH 製作的 FRU Sim v1.8.0 Windows 客製版。六個關卡使用台灣繁體中文，P3「啟示」加入安區基準與對應的八方場標。

**[下載 Windows 完整版](https://github.com/jerrysimon/FRU-Sim-zh-TW/releases/latest/download/FRU-Sim-1.8.0-zh-TW-Windows.zip)**。解壓縮後，執行資料夾內的 `fru-sim.exe`。

## 練習 P3 啟示

1. 從右上角選「啟示」，按齒輪開啟設定。
2. 在「起始站位／打法」選「安區基準」。模擬器會套用「繁中版場標」。
3. 關閉設定，選擇職責後按「重設」。開啟「觀戰模式」可觀看八人的跑位。

散開時依第一輪安全區的標色分組。坦補組走紅紫側，輸出組走黃藍側。四種起點各有順、逆時針兩種圖樣，這八種圖樣均已使用觀戰模式驗證。[使用說明](使用說明.md) · [詞彙表](GLOSSARY.md) · [弐式 P3 攻略](https://nishi-ffxiv.notion.site/P3-3405013ee28f805e8d18da2b0e24225a?pvs=21) · [ぬけまる影片的安區基準](https://www.youtube.com/watch?v=4gWtS7GWiFQ&t=801s)

## 從原版重建

需要 Python 3.11 以上版本，以及原作者 v1.8 發行頁的 Windows 檔案 `fru-sim-1.8.0.zip`。[WCGH 原版發行頁](https://github.com/WCGH/FRU-Sim/releases/tag/v1.8)

```powershell
python build.py .\fru-sim-1.8.0.zip
```

執行 `dist/FRU-Sim/fru-sim.exe` 啟動。建置程式會檢查上游 ZIP 的 SHA-256，並將 `patch/` 中的跑位腳本、場標與繁中詞庫寫入資源包。

這個版本的 `fru-sim.pck` SHA-256 為 `4431299ad095aa576b2767c5e03cc332b6a13a14df65fb35e0bab42922da5cc7`。
