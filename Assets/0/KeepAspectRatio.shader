Shader "Custom/KeepAspectRatio"
{
    Properties
    {
        _MainTex ("L", 2D) = "white" {}
        _PointTex ("point", 2D) = "white" {}
         _Color ("Color", Color) = (1,1,1,1)
        _OriginalSize ("Original Size", Range(0.1,3)) = 1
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
            
             // 计算准确的世界缩放
            float3 GetWorldScale()
            {
                float4x4 m = unity_ObjectToWorld;
                
                // 方法：提取旋转矩阵并计算缩放
                float3 scale;
                scale.x = length(float3(m[0].x, m[1].x, m[2].x));
                scale.y = length(float3(m[0].y, m[1].y, m[2].y));
                scale.z = length(float3(m[0].z, m[1].z, m[2].z));
                
                // 考虑uniform scaling标志
                if (unity_WorldToObject._m33 < 0)
                    scale = -scale;
                    
                return scale;
            }


            struct v2f
            {
                float4 pos : SV_POSITION;
                float2 uv : TEXCOORD0;
                float3 scale : TEXCOORD1;
            };
            fixed4 _Color;
            sampler2D _MainTex;
            sampler2D _PointTex;
            float _OriginalSize; // (width, height, 0, 0)
            
            v2f vert (appdata_base v)
            {
                v2f o;
                o.pos = UnityObjectToClipPos(v.vertex);
                o.uv = v.texcoord;
               o.scale = GetWorldScale();
                
                return o;
            }
            // z 1   
            fixed4 frag (v2f i) : SV_Target
            {
                float2 rate  =i.scale.xy/_OriginalSize;
                 float2 uv = float2( i.uv.x,i.uv.y)*rate;
                 //return tex2D(_PointTex, i.uv);
                float4 colL = 0;

                bool isL = false;
                //角
                if( uv.x< 1)
                {
                    //左下
                    if(uv.y< 1 )
                    {
                        colL += tex2D(_MainTex, uv);
                        isL =true;
                    }
                    //左上
                    else if( uv.y>rate.y- 1 )
                    {
                        colL += tex2D(_MainTex, float2(uv.x,rate.y- uv.y));
                        isL =true;
                    }
                }
                 else if( uv.x>rate.x- 1 )
                {
                    //右下
                    if(uv.y< 1)
                    {
                        colL += tex2D(_MainTex,float2(rate.x-uv.x, uv.y));
                        isL =true;
                    }
                    //右上
                    else if( uv.y>rate.y- 1)
                    {
                        colL += tex2D(_MainTex, float2(rate.x-uv.x,rate.y- uv.y));
                        isL =true;
                    }
                }
                 
                //tex2D(_MainTex, i.uv/_OriginalSize.zw);
              //虚线
              float4 colP = 0; 
              if (!isL) 
              {
                if( uv.x< 1)
                {
                    //左
                    colP += tex2D(_PointTex, uv);
                }
                 else if( uv.x>rate.x- 1 )
                { //右
                     colP += tex2D(_PointTex, float2(rate.x-uv.x,uv.y));
                   
                }
                  else if( uv.y<1)
                { //下
                     colP +=tex2D(_PointTex,uv);
                   
                }
                  else if( uv.y>rate.y- 1)
                { //上
                     colP += tex2D(_PointTex,float2(uv.x,rate.y-uv.y));
                   
                }

               }
              
               // colP.a=(1-colL.a)*colP.a;
               // colL+=colP*colP.a;
                colL +=colP;
                colL*=_Color;
                return colL;
            }
            ENDCG
        }
    }
}