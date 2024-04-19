#version 450
uniform vec4 _MainTex_TexelSize;
in vec3 in_POSITION0;
out vec4 vs_TEXCOORD0;
out vec4 vs_TEXCOORD1;
out vec4 vs_TEXCOORD2;
vec4 u_xlat0;
void main(){
  (gl_Position.xy = in_POSITION0.xy);
  (gl_Position.zw = vec2(0.0, 1.0));
  (u_xlat0 = (in_POSITION0.xyxy + vec4(1.0, 1.0, 1.0, 1.0)));
  (u_xlat0 = (u_xlat0 * vec4(0.5, 0.5, 0.5, 0.5)));
  //top left ,bottom left
  (vs_TEXCOORD0 = ((_MainTex_TexelSize.xyxy * vec4(-0.5, 0.5, -0.5, -0.5)) + u_xlat0.zwzw));
  (vs_TEXCOORD1 = ((_MainTex_TexelSize.xyxy * vec4(0.5, -0.5, 0.5, 0.5)) + u_xlat0));


  (vs_TEXCOORD2.xy = ((in_POSITION0.xy * vec2(0.5, 0.5)) + vec2(0.5, 0.5)));
  (vs_TEXCOORD2.zw = vec2(0.0, 0.0));
  return ;
}
