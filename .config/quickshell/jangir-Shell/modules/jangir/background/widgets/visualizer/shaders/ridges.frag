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

// Translucent contours with separate audio envelopes and drifting ridgelines.
void main() {
    float x = qt_TexCoord0.x;
    float y = 1.0 - qt_TexCoord0.y;
    float edge = smoothstep(0.0,0.14,min(x,1.0-x));
    vec4 layers = vec4(0.0);
    for (int i = 0; i < 3; ++i) {
        float k = float(i);
        float phase = x*13.0 + k*2.4 + u.time*(0.19+k*0.07);
        float t = mix(x,1.0-x,mod(k,2.0));
        float band = (0.06+0.88*t+0.045*sin(phase))*max(u.bandCount-1.0,0.0);
        float energy = spectrum(band);
        float h = (0.28+0.12*sin(phase)+0.05*sin(phase*2.3)+0.49*energy)*(1.0-0.25*k);
        float d = (y-h)*u.resolution.y;
        float aa = max(0.8, fwidth(d));
        float line = 1.0-smoothstep(0.0,1.15+aa,abs(d));
        float glow = exp2(-abs(d)*0.09);
        float fill = (1.0-smoothstep(-aa,aa,d))*mix(0.11,0.38,clamp(y/h,0.0,1.0));
        vec3 ink = i==0 ? u.color3.rgb : i==1 ? u.color2.rgb : u.color1.rgb;
        float a = min(1.0,fill+0.59*line+0.17*glow);
        vec3 rgb = mix(ink, vec3(1.0), line*0.42);
        layers = vec4(rgb*a,a)+layers*(1.0-a);
    }
    fragColor = layers*(edge*u.fade*u.qt_Opacity);
}
