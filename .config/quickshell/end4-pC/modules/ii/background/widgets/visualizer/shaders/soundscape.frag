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

// Compile one variant per effect with qsb --qt6 -D SILK, SKYLINE, TIDE or FIREFLIES.
float hash(float v) { return fract(sin(v*91.27+17.13)*12983.31); }
void main() {
    float x = qt_TexCoord0.x;
    float y = 1.0-qt_TexCoord0.y;
    float H = u.resolution.y;
    float X = x*u.resolution.x;
    float t = u.time;
    float edge = smoothstep(0.,0.115,min(x,1.-x));
    float n = max(1.,u.bandCount-1.);
    float beat = clamp(u.bass,0.,1.);
    vec3 a = mix(u.color1.rgb,u.color2.rgb,0.5+0.5*cos(6.283*x));
    vec3 b = mix(u.color3.rgb,u.color1.rgb,0.5+0.5*sin(9.*x+t*0.55));
    vec3 rgb = vec3(0.);
    float alpha = 0.;
#ifdef SILK
    float level = sqrt(max(0.,spectrum(x*n,false)));
    float amp = (0.055+0.32*level+0.035*beat)*edge;
    float mid = 0.32 + 0.065*sin(x*10.-t*0.8);
    for(int i=0;i<5;i++) {
        float f = float(i)/4.;
        float phase = 12.*x - t*1.06 + f*3.6;
        float wave = 0.64*sin(phase)+0.22*cos(phase*1.93+t*0.6)+0.14*sin(x*29.+t+f);
        float d = (y-mid-amp*wave)*H;
        float stroke = exp2(-d*d*0.74);
        float mist = exp2(-abs(d)*0.092);
        float ribbon = smoothstep(0.,2.,-d)*exp2(-abs(d)*0.035);
        float k = (0.76*stroke+0.14*mist+0.15*ribbon)*(0.7+0.3*cos(f*6.28));
        vec3 tint = mix(a,b,f);
        rgb += k*mix(tint,vec3(1.),0.24*stroke)*(1.-alpha);
        alpha += k*(1.-alpha);
    }
#elif defined(SKYLINE)
    float pitch = 14.;
    float id = floor(X/pitch);
    float uv = (id+0.5)*pitch/u.resolution.x;
    float pos = uv*n;
    float level = sqrt(max(0.,spectrum(pos,false)));
    float held = sqrt(max(0.,spectrum(pos,true)));
    float py = y*H-9.;
    float row = floor(py/7.);
    float count = floor(1.+level*H*0.106);
    float cap = max(count+1.,floor(2.+held*H*0.114));
    vec2 q = abs(vec2(mod(X,pitch)-7.,mod(py,7.)-3.5))-vec2(3.8,0.65);
    float cell = 1.-smoothstep(1.1,2.1,length(max(q,0.)));
    float glow = 0.16*exp2(-abs(py-count*7.)*0.074);
    float lit = row>=0. && row<count ? cell : 0.;
    float peak = row==cap ? cell : 0.;
    vec3 tint = mix(a,b,clamp(row/max(count,1.),0.,1.));
    alpha = clamp(glow+lit*0.87+peak*0.91,0.,1.);
    rgb = mix(tint,vec3(1.),0.56*peak)*alpha;
#elif defined(FIREFLIES)
    float level = sqrt(max(0.,spectrum(x*n,false)));
    float base = 0.13 + 0.33*level + 0.028*sin(23.*x+t);
    float d = abs(y-base)*H;
    alpha = 0.15*exp2(-d*0.052)+0.46*exp2(-d*d*0.86);
    rgb = a*alpha;
    for(int i=0;i<5;i++) {
        float f = float(i);
        float pitch = 14.+f*7.;
        float along = X+f*83.+5.*sin(t*0.71+f*3.);
        float seed = floor(along/pitch)+f*147.;
        float age = fract(hash(seed)+t*(0.11+hash(seed+8.)*0.19));
        float dx = mod(along,pitch)-pitch*0.5;
        float dy = (y-base-(age-0.18)*(0.13+0.37*hash(seed+31.)))*H;
        float r2 = dx*dx+dy*dy;
        float pulse = sin(3.14159*age);
        float light = exp2(-r2/(1.2+4.*hash(seed+4.))) + 0.18*exp2(-r2*0.027);
        float k = min(1.,light*pulse*(0.73+0.47*level+beat));
        rgb += mix(mix(a,b,hash(seed)),vec3(1.),0.54*k)*k*(1.-alpha);
        alpha += k*(1.-alpha);
    }
#elif defined(TIDE)
    // Let the upper contours linger at the peaks as the lower ones recede.
    float live = sqrt(clamp(spectrum(x*n,false),0.,1.));
    float held = sqrt(clamp(spectrum(x*n,true),0.,1.));
    for (int i=0;i<8;i++) {
        float f = float(i)/7.;
        float swell = sin(13.*x-t+f*2.) + 0.4*cos(24.*x+t*0.7-f);
        float crest = 0.06 + f*0.18 + (0.14+0.42*f)*mix(live,held,f)
                    + (0.025+0.035*beat)*swell;
        float d = abs(y-crest)*H;
        float line = 1.-smoothstep(0.3,1.65,d);
        float k = (0.72*line+0.22*exp2(-0.19*d))*(0.42+0.58*f);
        rgb += mix(mix(a,b,f),vec3(1.),0.35*f*line)*k*(1.-alpha);
        alpha += k*(1.-alpha);
    }
#endif
    fragColor = vec4(rgb,alpha)*edge*u.fade*u.qt_Opacity;
}
