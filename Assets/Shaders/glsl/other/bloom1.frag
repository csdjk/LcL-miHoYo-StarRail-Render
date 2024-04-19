// Bloom Down Sample
#version 450
layout(location = 0) uniform sampler2D _MainTex;
in vec4 vs_TEXCOORD0;
in vec4 vs_TEXCOORD1;
layout(location = 0) out vec4 SV_Target0;
vec4 u_xlat16_0;
vec4 u_xlat10_0;
vec4 u_xlat10_1;
void main(){
  (u_xlat10_0 = texture(_MainTex, vs_TEXCOORD0.xy));
  (u_xlat10_1 = texture(_MainTex, vs_TEXCOORD0.zw));
  (u_xlat16_0 = (u_xlat10_0 + u_xlat10_1));
  (u_xlat10_1 = texture(_MainTex, vs_TEXCOORD1.xy));
  (u_xlat16_0 = (u_xlat16_0 + u_xlat10_1));
  (u_xlat10_1 = texture(_MainTex, vs_TEXCOORD1.zw));
  (u_xlat16_0 = (u_xlat16_0 + u_xlat10_1));
  (SV_Target0 = (u_xlat16_0 * vec4(0.25, 0.25, 0.25, 0.25)));
  return ;
}
