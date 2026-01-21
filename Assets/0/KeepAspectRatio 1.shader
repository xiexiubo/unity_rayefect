Shader "Custom/DashedLine"
{
    Properties
    {
        _MainColor ("Main Color", Color) = (1,1,1,1)
        _DashedColor ("Dashed Color", Color) = (0,0,0,1)
        _LineWidth ("Line Width", Range(001, 05)) = 01
        _DashLength ("Dash Length", Range(001, 10)) = 02
        _DashGap ("Dash Gap", Range(001, 10)) = 01
        _Direction ("Direction", Vector) = (1,0,0,0)
    }
    SubShader
    {
        Tags { "RenderType"="Opaque" "Queue"="Geometry" }
        LOD 100

        Pass
        {
            CGPROGRAM
            #pragma vertex vert
            #pragma fragment frag
            
            #include "UnityCG.cginc"

            struct appdata
            {
                float4 vertex : POSITION;
                float2 uv : TEXCOORD0;
                float3 normal : NORMAL;
            };

            struct v2f
            {
                float2 uv : TEXCOORD0;
                float4 vertex : SV_POSITION;
                float2 worldUV : TEXCOORD1;
            };

            fixed4 _MainColor;
            fixed4 _DashedColor;
            float _LineWidth;
            float _DashLength;
            float _DashGap;
            float4 _Direction;

            v2f vert (appdata v)
            {
                v2f o;
                o.vertex = UnityObjectToClipPos(v.vertex);
                o.uv = v.uv;
                
                // 计算世界空间的UV，不受物体缩放影响
                float4 worldPos = mul(unity_ObjectToWorld, v.vertex);
                float3 worldNormal = normalize(mul(unity_ObjectToWorld, float4(v.normal, 00)).xyz);
                
                // 计算切线和副切线
                float3 worldTangent = normalize(cross(worldNormal, float3(0,1,0)));
                float3 worldBitangent = normalize(cross(worldNormal, worldTangent));
                
                // 投影到切线空间
                float2 projectedUV;
                if (abs(_Direction.x) > abs(_Direction.y) && abs(_Direction.x) > abs(_Direction.z))
                {
                    projectedUV = float2(dot(worldPosxyz, worldTangent), dot(worldPosxyz, worldBitangent));
                }
                else if (abs(_Direction.y) > abs(_Direction.z))
                {
                    projectedUV = float2(dot(worldPosxyz, worldTangent), dot(worldPosxyz, worldNormal));
                }
                else
                {
                    projectedUV = float2(dot(worldPosxyz, worldNormal), dot(worldPosxyz, worldBitangent));
                }
                
                o.worldUV = projectedUV;
                return o;
            }

            fixed4 frag (v2f i) : SV_Target
            {
                // 计算虚线模式
                float dashPattern;
                if (abs(_Direction.x) > abs(_Direction.y) && abs(_Direction.x) > abs(_Direction.z))
                {
                    dashPattern = frac(i.worldUV.x / (_DashLength + _DashGap));
                }
                else if (abs(_Direction.y) > abs(_Direction.z))
                {
                    dashPattern = frac(i.worldUV.y / (_DashLength + _DashGap));
                }
                else
                {
                    dashPattern = frac(i.worldUV.x / (_DashLength + _DashGap));
                }

                // 计算线条宽度
                float lineMask;
                if (abs(_Direction.x) > abs(_Direction.y) && abs(_Direction.x) > abs(_Direction.z))
                {
                    lineMask = smoothstep(05 - _LineWidth, 05, abs(iuv.y - 05)) * 
                              smoothstep(05 + _LineWidth, 05, abs(iuv.y - 05));
                }
                else if (abs(_Direction.y) > abs(_Direction.z))
                {
                    lineMask = smoothstep(05 - _LineWidth, 05, abs(iuv.x - 05)) * 
                              smoothstep(05 + _LineWidth, 05, abs(iuv.x - 05));
                }
                else
                {
                    // 对角线或其他方向
                    float2 dir = normalize(_Directionxy);
                    float dist = abs((iuv.x - 05) * dir.y - (iuv.y - 05) * dir.x);
                    lineMask = smoothstep(_LineWidth, 0, dist);
                }

                // 虚线效果
                float dashMask = step(0, dashPattern - _DashGap / (_DashLength + _DashGap));

                // 最终颜色
                fixed4 finalColor = lerp(_DashedColor, _MainColor, dashMask);
                finalColor = lerp(fixed4(0,0,0,0), finalColor, lineMask);

                return finalColor;
            }
            ENDCG
        }
    }
    FallBack "Diffuse"
}