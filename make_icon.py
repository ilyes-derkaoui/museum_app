from PIL import Image, ImageDraw

def main():
    img = Image.open('assets/images/app_icon.jpg').convert('RGBA')
    
    # 1. Extract background color from top-left pixel
    bg_color = img.getpixel((0, 0))
    bg_img = Image.new('RGBA', img.size, bg_color)
    bg_img.save('assets/images/app_icon_bg.png')
    
    # 2. Create foreground image with padding
    # Android adaptive icon safe zone is 66% of the image size.
    # We scale down to 75% to ensure it fits well inside any mask (circle, squircle).
    fg_img = Image.new('RGBA', img.size, (0, 0, 0, 0))
    scale_factor = 0.75
    new_size = (int(img.width * scale_factor), int(img.height * scale_factor))
    resized_img = img.resize(new_size, Image.Resampling.LANCZOS)
    
    # Optional: Apply circular mask to the foreground to make the inner image a perfect circle
    mask = Image.new('L', new_size, 0)
    draw = ImageDraw.Draw(mask)
    draw.ellipse((0, 0, new_size[0], new_size[1]), fill=255)
    resized_img.putalpha(mask)
    
    offset_x = (img.width - new_size[0]) // 2
    offset_y = (img.height - new_size[1]) // 2
    fg_img.paste(resized_img, (offset_x, offset_y), resized_img)
    
    fg_img.save('assets/images/app_icon_fg.png')
    print("Successfully generated app_icon_bg.png and app_icon_fg.png")

if __name__ == '__main__':
    main()
