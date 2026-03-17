import sys
import os
from datetime import datetime

# Create logs folder if it doesn't exist
os.makedirs('logs', exist_ok=True)

# Generate timestamped filename
timestamp = datetime.now().strftime('%Y%m%d_%H%M%S')
archive_log = f'logs/comfyui_{timestamp}.log'

with open('comfyui.log', 'w', encoding='utf-8', errors='replace') as f, \
     open(archive_log, 'w', encoding='utf-8', errors='replace') as archive:
    for line in sys.stdin:
        sys.stdout.write(line)
        sys.stdout.flush()
        # Handle surrogate characters from Windows console
        clean_line = line.encode('utf-8', errors='replace').decode('utf-8')
        f.write(clean_line)
        f.flush()
        archive.write(clean_line)
        archive.flush()
