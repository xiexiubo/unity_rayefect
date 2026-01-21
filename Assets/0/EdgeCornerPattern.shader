Shader "Custom/BorderWithDashedLines"
{
    Properties
    {       
        _Color ("Color", Color) = (1,1,1,1)
        
        // 虚线纹理（图A - 用于四条边）
        _DashedTex ("Dashed Texture", 2D) = "white" {}
        
        // 角纹理（图B - 用于四个角）
        _CornerTex ("Corner Texture", 2D) = "white" {}
        _CornerSize ("Corner Size", Range(0.01, 0.3)) = 0.1
      
    }
    
    SubShader
    {
        Tags
        {
            "Queue"="Transparent"
            "RenderType"="Transparent"
            "IgnoreProjector"="True"
        }
        
        Blend SrcAlpha OneMinusSrcAlpha
        ZWrite Off
        Cull Off
        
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
                float4 color : COLOR;
            };
            
            struct v2f
            {
                float2 uv : TEXCOORD0;
                float2 uv7 : TEXCOORD2;
                float4 vertex : SV_POSITION;
                float4 color : COLOR;
                float2 screenPos : TEXCOORD1;  // 用于屏幕空间坐标
            };
            
            sampler2D _MainTex;
            float4 _MainTex_ST;
            fixed4 _Color;
            
            sampler2D _DashedTex;
            
            sampler2D _CornerTex;
            
            
            v2f vert (appdata v)
            {
                v2f o;
                o.vertex = UnityObjectToClipPos(v.vertex);
                o.uv = TRANSFORM_TEX(v.uv, _MainTex);
                o.uv = TRANSFORM_TEX(v.uv, _MainTex);
                o.color = v.color;
                
                // 计算局部坐标（用于确定边框位置）
                o.localPos = v.vertex.xy;
                
                // 计算屏幕空间UV（用于保持虚线大小不随物体缩放）
                o.screenPos = ComputeScreenPos(o.vertex).xy * _ScreenParams.xy;
                
                // 计算对象的世界缩放
                float3 worldScale = float3(
                    length(unity_ObjectToWorld._m00_m10_m20),
                    length(unity_ObjectToWorld._m01_m11_m21),
                    length(unity_ObjectToWorld._m02_m12_m22)
                );
                o.worldScale = worldScale.xy;
                
                return o;
            }
        
            
            fixed4 frag (v2f i) : SV_Target
            {
               
                return finalColor;
            }
            ENDCG
        }
    }
    
    FallBack "UI/Default"
}