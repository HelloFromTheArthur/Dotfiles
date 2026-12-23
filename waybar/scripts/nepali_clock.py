#!/home/arthur/.config/waybar/venv/bin/python
import datetime
import json
try:
    import nepali_datetime
    
    # Get current Nepali Date and Standard Time
    bs_date = nepali_datetime.date.today()
    now = datetime.datetime.now()
    
    # Format to "Sat 04/23 ~ 18:25"
    day_str = now.strftime("%a")
    date_str = bs_date.strftime("%m/%d")
    time_str = now.strftime("%H:%M")
    
    text = f"{day_str} {date_str} ~ {time_str}"
    
    # Tooltip showing the English date
    tooltip = f"Gregorian: {now.strftime('%A, %d %B %Y')}"
    
    print(json.dumps({"text": text, "tooltip": tooltip}))
except ImportError:
    print(json.dumps({"text": "Error", "tooltip": "Please install nepali-datetime module"}))
