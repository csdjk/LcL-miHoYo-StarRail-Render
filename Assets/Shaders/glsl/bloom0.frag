#version 450
uniform float _BloomThreshold;
uniform float _BloomR;
uniform float _BloomG;
uniform float _BloomB;

// _BloomB       0.00    float
// _BloomG       0.00    float
// _BloomR       0.00    float
// _BloomThreshold 0.70    float

layout(location = 0) uniform sampler2D _MainTex;
in vec4 vs_TEXCOORD2;
layout(location = 0) out vec4 SV_Target0;
vec4 u_xlat16_0;
vec4 u_xlat10_1;
void main(){
  (u_xlat16_0.xy = ((-vec2(_BloomR, _BloomG)) + vec2(1.0, 1.0)));
  (u_xlat16_0.w = ((-_BloomB) + 1.0));
  (u_xlat16_0.xyz = (u_xlat16_0.xyw * vec3(vec3(_BloomThreshold, _BloomThreshold, _BloomThreshold))));
  (u_xlat10_1 = texture(_MainTex, vs_TEXCOORD2.xy));
  (u_xlat16_0.xyz = ((-u_xlat16_0.xyz) + u_xlat10_1.xyz));
  (SV_Target0.w = u_xlat10_1.w);
  (SV_Target0.xyz = max(u_xlat16_0.xyz, vec3(0.0, 0.0, 0.0)));
  return ;
}
