#version 440
layout(location=0) in vec2 qt_TexCoord0;
layout(location=0) out vec4 fragColor;
layout(std140, binding=0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    float time;
    float bass;
    float fade;
    vec2 resolution;
    float bandCount;
    float hasCover;
    vec4 color1, color2, color3;
    vec4 b0,b1,b2,b3,b4,b5,b6,b7,b8,b9,b10,b11,b12;
    vec4 p0,p1,p2,p3,p4,p5,p6,p7,p8,p9,p10,p11,p12;
} u;

float sampleBand(int i, bool peak) {
    i = clamp(i, 0, max(0, int(u.bandCount)-1));
    int k = i / 4;
    vec4 v = k == 0 ? u.b0 : k == 1 ? u.b1 : k == 2 ? u.b2 :
             k == 3 ? u.b3 : k == 4 ? u.b4 : k == 5 ? u.b5 :
             k == 6 ? u.b6 : k == 7 ? u.b7 : k == 8 ? u.b8 :
             k == 9 ? u.b9 : k == 10 ? u.b10 : k == 11 ? u.b11 : u.b12;
    if (peak) {
    v = k == 0 ? u.p0 : k == 1 ? u.p1 : k == 2 ? u.p2 :
             k == 3 ? u.p3 : k == 4 ? u.p4 : k == 5 ? u.p5 :
             k == 6 ? u.p6 : k == 7 ? u.p7 : k == 8 ? u.p8 :
             k == 9 ? u.p9 : k == 10 ? u.p10 : k == 11 ? u.p11 : u.p12;
    }
    return v[i - k*4];
}

// Cubic B-spline interpolation keeps neighboring tips on a smooth contour.
float spectrum(float x, bool peak) {
    int i = int(floor(x));
    float f = fract(x), g = 1.0-f;
    vec4 w = vec4(g*g*g, 4.0-6.0*f*f+3.0*f*f*f,
                  4.0-6.0*g*g+3.0*g*g*g, f*f*f);
    return dot(w, vec4(sampleBand(i-1, peak), sampleBand(i, peak), sampleBand(i+1, peak), sampleBand(i+2, peak))) / 6.0;
}

void main() {
    float halfW = u.resolution.x * 0.5;
    float count = max(16.0, floor(halfW / 8.5));
    float pitch = halfW/count;
    float x = abs(qt_TexCoord0.x-0.5)*u.resolution.x;
    float t = (floor(x/pitch)+0.5)/count;
    float dx = mod(x,pitch)-pitch*0.5;
    float edge = 1.0-smoothstep(0.78,1.0,t);
    float band = (0.5 + 0.5*t)*max(0.0,u.bandCount-1.0);
    float level = spectrum(band, false);
    float h = 4.0+u.resolution.y*0.68*sqrt(level)*mix(0.52,1.0,level)*(0.50+0.50*edge);
    float y = (0.765-qt_TexCoord0.y)*u.resolution.y;
    bool mirror = y < 0.0;
    float z = mirror ? -y*2.1 : y;
    float r = min(pitch*0.225, 2.1);
    float d = length(vec2(dx,z-clamp(z,r,h-r)))-r;
    float bar = 1.0-smoothstep(-0.68,0.68,d);
    float tip = exp2(-abs(z-h)*0.24);
    float glow = exp2(-abs(z-h)*0.068);
    float wash = exp2(-z*0.034);
    vec3 base = mix(u.color1.rgb,u.color2.rgb,smoothstep(0.0,0.85,t));
    vec3 crest = mix(base,u.color3.rgb,0.50);
    vec3 rgb = mix(base,crest,clamp(z/h,0.0,1.0));
    rgb = mix(rgb,vec3(1.0),0.12+0.48*tip);
    float light = (0.11+0.12*u.bass)*glow+0.10*wash;
    float alpha = bar*0.91 + (1.0-bar)*light;
    vec3 premul = rgb*bar*0.91 + (1.0-bar)*light*base;
    // The held peak rises with the music, then settles back toward the bar.
    if (!mirror && y > h + 2.0) {
        float peak = spectrum(band, true);
        float held = 4.0 + u.resolution.y*0.68*sqrt(peak)*mix(0.52,1.0,peak)*(0.50+0.50*edge);
        float lift = max(0.0, held-h);
        float center = h + 7.0 + 0.78*lift;
        float dist = length(vec2(dx*0.79, y-center));
        float pebble = 1.0-smoothstep(1.02,2.22,dist);
        float strength = smoothstep(0.008,0.10,peak);
        float a = strength*(0.90*pebble + 0.10*exp2(-0.20*dist*dist));
        vec3 pearl = mix(u.color3.rgb,vec3(1.0),0.32);
        premul = mix(premul,pearl,a);
        alpha = mix(alpha,1.0,a);
    }
    float opacity = edge*u.fade*u.qt_Opacity;
    if (mirror) opacity *= 0.49*exp2(y*0.053)*(1.0-smoothstep(0.15,0.235,-y/u.resolution.y));
    fragColor = vec4(premul,alpha)*opacity;
}
