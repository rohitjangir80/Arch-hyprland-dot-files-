#version 440
layout(location=0) in vec2 qt_TexCoord0;
layout(location=0) out vec4 fragColor;
layout(std140,binding=0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    float phase;
    float corner;
    vec2 extent;
    vec4 tint;
    vec4 accent;
} u;

void main() {
    vec2 p = (qt_TexCoord0-0.5)*u.extent;
    vec2 side = 0.5*u.extent-vec2(18.0+u.corner);
    vec2 q = abs(p)-side;
    float d = length(max(q,0.0))+min(max(q.x,q.y),0.0)-u.corner;
    if (d < -5.0 || d > 17.0) discard;
    float quadrant = side.x+side.y+1.57079633*u.corner;
    float s = q.x <= 0.0 ? abs(p.x) : q.y <= 0.0 ? quadrant-abs(p.y)
        : side.x+u.corner*atan(q.x,q.y);
    if (p.y>0.0) s = 2.0*quadrant-s;
    if (p.x<0.0) s = 4.0*quadrant-s;

    float turn = s/(4.0*quadrant);
    float wave = 0.5+0.5*cos(6.2831853*(turn*3.0-u.phase*2.0));
    vec3 a = clamp(u.tint.rgb*1.9-0.85,0.0,1.0);
    vec3 b = clamp(u.accent.rgb*1.9-0.85,0.0,1.0);
    vec3 color = mix(a,b,wave);
    float glow = exp2(-0.035*d*d)*(0.13+0.19*wave);
    float rim = exp2(-1.7*(d+0.65)*(d+0.65))*(0.28+0.48*wave);
    float trail = 0.0;
    float light = 0.0;
    // Three staggered points, with tapered tails and a soft four-point glint.
    for (int i=0;i<3;++i) {
        float offset = float(i)/3.0;
        float x = (fract(turn+u.phase+offset+0.5)-0.5)*4.0*quadrant;
        float y = d-2.7-1.6*sin(6.2831853*(u.phase*3.0+offset));
        float pulse = 0.65+0.35*sin(6.2831853*(u.phase*5.0+offset));
        trail += exp2(-abs(x)*0.017-y*y*0.85)*smoothstep(-4.0,1.0,x);
        light += pulse*(exp2(-0.19*(x*x+y*y))+
            exp2(-0.028*x*x-2.8*y*y)+exp2(-2.8*x*x-0.09*y*y));
    }
    float alpha = min(1.0,glow+rim+0.69*trail+light)*u.qt_Opacity;
    alpha *= smoothstep(-5.0,-3.0,d)*(1.0-smoothstep(13.0,17.0,d));
    fragColor = vec4(mix(color,vec3(1.0),min(1.0,light+0.25*trail))*alpha,alpha);
}
