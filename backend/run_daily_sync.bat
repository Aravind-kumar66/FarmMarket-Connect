
@echo off
cd /d "E:\FarmMarket_Development\FarmMarket_Connect\backend"

echo ========================================
echo FarmMarket Connect Daily Mandi Sync
echo Started: %date% %time%
echo ========================================

"..\.venv\Scripts\python.exe" "sync_mandi_prices.py" >> "sync_log.txt" 2>&1

echo Finished: %date% %time%
