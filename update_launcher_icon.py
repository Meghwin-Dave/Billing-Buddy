from PIL import Image
import os

src = r"C:\Users\Bluexkye-react2\Desktop\billing\import_invoice _ Odoo Apps Store.png" 
project_root = r"C:\Users\Bluexkye-react2\Desktop\billing\billing" 
res_dir = os.path.join(project_root, "android", "app", "src", "main", "res") 
sizes = {
    "mipmap-mdpi": 48,
    "mipmap-hdpi": 72,
    "mipmap-xhdpi": 96,
    "mipmap-xxhdpi": 144,
    "mipmap-xxxhdpi": 192,
}

with Image.open(src) as base:
    base = base.convert("RGBA")
    for folder, size in sizes.items():
        dest_dir = os.path.join(res_dir, folder)
        os.makedirs(dest_dir, exist_ok=True)
        dest_path = os.path.join(dest_dir, "ic_launcher.png")
        resized = base.resize((size, size), Image.LANCZOS)
        resized.save(dest_path, format="PNG")
        print(f"Replaced {dest_path} with size {size}x{size}")
