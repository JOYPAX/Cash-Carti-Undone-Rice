#version 330

in vec2 texcoord;             // texture coordinate of the fragment
uniform sampler2D tex;        // texture of the window

ivec2 window_size = textureSize(tex, 0); // Size of the window
ivec2 window_center = ivec2(window_size.x/2, window_size.y/2);

vec4 default_post_processing(vec4 c);

float max_opacity = 0.9;
float opacity_threshold(float opacity)
{
  if (opacity >= max_opacity)
  {
    return 1.0;
  }
  else 
  {
    return min(1.0, opacity/max_opacity);
  }
}

// دالة توليد رقم عشوائي زائف بناءً على إحداثيات السطور
float rand(float co) {
    return fract(sin(co * 12.9898) * 43758.5453);
}

// دالة الأنيميشن المحدثة لتأثير الـ Glitch
vec4 anim(float time) {
    // قوة الإزاحة تقل كلما اقترب الوقت من 1.0 (اكتمال الفتح)
    float glitch_amount = (1.0 - time) * 0.05; 
    
    // تحويل إحداثيات texcoord الحالية إلى بكسلات فعلية لتتوافق مع texelFetch
    vec2 pixel_coord = texcoord;
    
    // تقسيم النافذة إلى شرائح أفقية عشوائية بناءً على البكسلات
    float sliceY = floor(pixel_coord.y / 15.0); 
    
    // إذا تحقق الشرط العشوائي بناءً على الوقت الحالي، نقوم بإزاحة السطر أفقياً
    if (rand(sliceY) < (1.0 - time)) {
        // إزاحة عشوائية يميناً أو يساراً مضروبة في حجم عرض النافذة
        pixel_coord.x += (rand(sliceY + 1.0) - 0.5) * glitch_amount * window_size.x;
    }
    
    // جلب البكسل من الإحداثيات الجديدة (المشوشة)
    // استخدام clamp لضمان عدم خروج الإحداثيات عن أبعاد النافذة
    ivec2 final_coord = ivec2(clamp(pixel_coord.x, 0.0, float(window_size.x - 1)), 
                              clamp(pixel_coord.y, 0.0, float(window_size.y - 1)));
                              
    vec4 c = texelFetch(tex, final_coord, 0);
    
    // إضافة لمسة لونيّة (تأثير تفكك ألوان RGB الخفيف) زادت من جمالية الـ Glitch
    if (rand(sliceY) > 0.4 && time < 0.8) {
        c.r += glitch_amount * 1.5; // حقن اللون الأحمر في المناطق المشوشة
    }
    
    return c;
}

// Default window shader
vec4 window_shader() {
    vec4 c = texelFetch(tex, ivec2(texcoord), 0);
    c = default_post_processing(c);
    float opacity = opacity_threshold(c.w);
    if (opacity != 1.0)
    {
        c = anim(opacity);
    }
    return default_post_processing(c);
}

