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

float sampleBand(int i) {
    i = clamp(i, 0, max(0, int(u.bandCount)-1));
    int k = i / 4;
    vec4 v = k == 0 ? u.b0 : k == 1 ? u.b1 : k == 2 ? u.b2 :
             k == 3 ? u.b3 : k == 4 ? u.b4 : k == 5 ? u.b5 :
             k == 6 ? u.b6 : k == 7 ? u.b7 : k == 8 ? u.b8 :
             k == 9 ? u.b9 : k == 10 ? u.b10 : k == 11 ? u.b11 : u.b12;
    return v[i - k*4];
}

// Cubic B-spline interpolation keeps neighboring tips on a smooth contour.
float spectrum(float x) {
    int i = int(floor(x));
    float f = fract(x), g = 1.0-f;
    vec4 w = vec4(g*g*g, 4.0-6.0*f*f+3.0*f*f*f,
                  4.0-6.0*g*g+3.0*g*g*g, f*f*f);
    return dot(w, vec4(sampleBand(i-1), sampleBand(i), sampleBand(i+1), sampleBand(i+2))) / 6.0;
}

// An elliptical fan of fine rays around a rising sun.
void main() {
    vec2 p = vec2((qt_TexCoord0.x-0.5)*2.0, 1.0-qt_TexCoord0.y);
    float r = length(p);
    float angle = atan(p.x,max(p.y,0.00001));
    float count = clamp(floor(u.resolution.x/14.0),44.0,168.0);
    float ray = angle*count/3.14159265;
    float t = abs(floor(ray+0.5))*2.0/count;
    float level = spectrum(t*max(0.0,u.bandCount-1.0));
    float start = 0.26 + 0.012*u.bass;
    float tip = start + 0.055 + 0.60*sqrt(level);
    float width = max(fwidth(ray),0.001);
    float stroke = 1.0-smoothstep(0.10,0.10+width,abs(fract(ray+0.5)-0.5));
    float len = max(fwidth(r),0.001);
    float beam = stroke*smoothstep(start,start+len,r)*(1.0-smoothstep(tip,tip+len,r));
    float halo = exp2(-abs(r-start)*12.0);
    float ring = 1.0-smoothstep(0.002,0.002+len,abs(r-start+0.026));
    float core = 0.28*(1.0-smoothstep(0.0,start,r));
    vec3 ink = mix(u.color1.rgb,u.color2.rgb,smoothstep(0.0,0.75,t));
    ink = mix(ink,u.color3.rgb,smoothstep(start,tip,r));
    ink = mix(ink,vec3(1.0),0.36*ring+0.24*beam);
    float a = min(1.0,0.88*beam+0.73*ring+0.21*halo+core);
    fragColor = vec4(ink,1.0)*(a*u.fade*u.qt_Opacity);
}
