from time import sleep
from datetime import datetime

def lambda_handler(event, context):
    func_name = "F"
    start_time = datetime.now()
    print(f"[{func_name}] ENTER at {start_time.strftime('%Y-%m-%d %H:%M:%S.%f')[:-3]}")
    
    data = event
    sleep(1)
    result = f'{data}-F'
    
    end_time = datetime.now()
    duration = (end_time - start_time).total_seconds()
    print(f"[{func_name}] EXIT at {end_time.strftime('%Y-%m-%d %H:%M:%S.%f')[:-3]} (duration: {duration:.3f}s)")
    
    return result
