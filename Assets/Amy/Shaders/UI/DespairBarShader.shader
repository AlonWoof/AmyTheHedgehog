// Made with Amplify Shader Editor v1.9.1.5
// Available at the Unity Asset Store - http://u3d.as/y3X 
Shader "AlonWoof/Amy/DespairBarShader"
{
    Properties
    {
        [PerRendererData] _MainTex ("Sprite Texture", 2D) = "white" {}
        _Color ("Tint", Color) = (1,1,1,1)

        _StencilComp ("Stencil Comparison", Float) = 8
        _Stencil ("Stencil ID", Float) = 0
        _StencilOp ("Stencil Operation", Float) = 0
        _StencilWriteMask ("Stencil Write Mask", Float) = 255
        _StencilReadMask ("Stencil Read Mask", Float) = 255

        _ColorMask ("Color Mask", Float) = 15

        [Toggle(UNITY_UI_ALPHACLIP)] _UseUIAlphaClip ("Use Alpha Clip", Float) = 0

        _Float0("Float 0", Range( 0 , 100)) = 0.1

    }

    SubShader
    {
		LOD 0

        Tags { "Queue"="Transparent" "IgnoreProjector"="True" "RenderType"="Transparent" "PreviewType"="Plane" "CanUseSpriteAtlas"="True" }

        Stencil
        {
        	Ref [_Stencil]
        	ReadMask [_StencilReadMask]
        	WriteMask [_StencilWriteMask]
        	Comp [_StencilComp]
        	Pass [_StencilOp]
        }


        Cull Off
        Lighting Off
        ZWrite Off
        ZTest [unity_GUIZTestMode]
        Blend One OneMinusSrcAlpha
        ColorMask [_ColorMask]

        
        Pass
        {
            Name "Default"
        CGPROGRAM
            
            #pragma vertex vert
            #pragma fragment frag
            #pragma target 3.0

            #include "UnityCG.cginc"
            #include "UnityUI.cginc"

            #pragma multi_compile_local _ UNITY_UI_CLIP_RECT
            #pragma multi_compile_local _ UNITY_UI_ALPHACLIP

            struct appdata_t
            {
                float4 vertex   : POSITION;
                float4 color    : COLOR;
                float2 texcoord : TEXCOORD0;
                UNITY_VERTEX_INPUT_INSTANCE_ID
                
            };

            struct v2f
            {
                float4 vertex   : SV_POSITION;
                fixed4 color    : COLOR;
                float2 texcoord  : TEXCOORD0;
                float4 worldPosition : TEXCOORD1;
                float4  mask : TEXCOORD2;
                UNITY_VERTEX_OUTPUT_STEREO
                float4 ase_texcoord3 : TEXCOORD3;
            };

            sampler2D _MainTex;
            fixed4 _Color;
            fixed4 _TextureSampleAdd;
            float4 _ClipRect;
            float4 _MainTex_ST;
            float _UIMaskSoftnessX;
            float _UIMaskSoftnessY;

            uniform float _Float0;
            		float2 voronoihash99( float2 p )
            		{
            			
            			p = float2( dot( p, float2( 127.1, 311.7 ) ), dot( p, float2( 269.5, 183.3 ) ) );
            			return frac( sin( p ) *43758.5453);
            		}
            
            		float voronoi99( float2 v, float time, inout float2 id, inout float2 mr, float smoothness, inout float2 smoothId )
            		{
            			float2 n = floor( v );
            			float2 f = frac( v );
            			float F1 = 8.0;
            			float F2 = 8.0; float2 mg = 0;
            			for ( int j = -1; j <= 1; j++ )
            			{
            				for ( int i = -1; i <= 1; i++ )
            			 	{
            			 		float2 g = float2( i, j );
            			 		float2 o = voronoihash99( n + g );
            					o = ( sin( time + o * 6.2831 ) * 0.5 + 0.5 ); float2 r = f - g - o;
            					float d = 0.5 * dot( r, r );
            			 //		if( d<F1 ) {
            			 //			F2 = F1;
            			 			float h = smoothstep(0.0, 1.0, 0.5 + 0.5 * (F1 - d) / smoothness); F1 = lerp(F1, d, h) - smoothness * h * (1.0 - h);mg = g; mr = r; id = o;
            			 //		} else if( d<F2 ) {
            			 //			F2 = d;
            			
            			 //		}
            			 	}
            			}
            			return F1;
            		}
            
            		float2 voronoihash100( float2 p )
            		{
            			
            			p = float2( dot( p, float2( 127.1, 311.7 ) ), dot( p, float2( 269.5, 183.3 ) ) );
            			return frac( sin( p ) *43758.5453);
            		}
            
            		float voronoi100( float2 v, float time, inout float2 id, inout float2 mr, float smoothness, inout float2 smoothId )
            		{
            			float2 n = floor( v );
            			float2 f = frac( v );
            			float F1 = 8.0;
            			float F2 = 8.0; float2 mg = 0;
            			for ( int j = -1; j <= 1; j++ )
            			{
            				for ( int i = -1; i <= 1; i++ )
            			 	{
            			 		float2 g = float2( i, j );
            			 		float2 o = voronoihash100( n + g );
            					o = ( sin( time + o * 6.2831 ) * 0.5 + 0.5 ); float2 r = f - g - o;
            					float d = 0.5 * dot( r, r );
            			 //		if( d<F1 ) {
            			 //			F2 = F1;
            			 			float h = smoothstep(0.0, 1.0, 0.5 + 0.5 * (F1 - d) / smoothness); F1 = lerp(F1, d, h) - smoothness * h * (1.0 - h);mg = g; mr = r; id = o;
            			 //		} else if( d<F2 ) {
            			 //			F2 = d;
            			
            			 //		}
            			 	}
            			}
            			return F1;
            		}
            
            		float2 voronoihash101( float2 p )
            		{
            			
            			p = float2( dot( p, float2( 127.1, 311.7 ) ), dot( p, float2( 269.5, 183.3 ) ) );
            			return frac( sin( p ) *43758.5453);
            		}
            
            		float voronoi101( float2 v, float time, inout float2 id, inout float2 mr, float smoothness, inout float2 smoothId )
            		{
            			float2 n = floor( v );
            			float2 f = frac( v );
            			float F1 = 8.0;
            			float F2 = 8.0; float2 mg = 0;
            			for ( int j = -1; j <= 1; j++ )
            			{
            				for ( int i = -1; i <= 1; i++ )
            			 	{
            			 		float2 g = float2( i, j );
            			 		float2 o = voronoihash101( n + g );
            					o = ( sin( time + o * 6.2831 ) * 0.5 + 0.5 ); float2 r = f - g - o;
            					float d = 0.5 * dot( r, r );
            			 //		if( d<F1 ) {
            			 //			F2 = F1;
            			 			float h = smoothstep(0.0, 1.0, 0.5 + 0.5 * (F1 - d) / smoothness); F1 = lerp(F1, d, h) - smoothness * h * (1.0 - h);mg = g; mr = r; id = o;
            			 //		} else if( d<F2 ) {
            			 //			F2 = d;
            			
            			 //		}
            			 	}
            			}
            			return F1;
            		}
            
            float3 mod2D289( float3 x ) { return x - floor( x * ( 1.0 / 289.0 ) ) * 289.0; }
            float2 mod2D289( float2 x ) { return x - floor( x * ( 1.0 / 289.0 ) ) * 289.0; }
            float3 permute( float3 x ) { return mod2D289( ( ( x * 34.0 ) + 1.0 ) * x ); }
            float snoise( float2 v )
            {
            	const float4 C = float4( 0.211324865405187, 0.366025403784439, -0.577350269189626, 0.024390243902439 );
            	float2 i = floor( v + dot( v, C.yy ) );
            	float2 x0 = v - i + dot( i, C.xx );
            	float2 i1;
            	i1 = ( x0.x > x0.y ) ? float2( 1.0, 0.0 ) : float2( 0.0, 1.0 );
            	float4 x12 = x0.xyxy + C.xxzz;
            	x12.xy -= i1;
            	i = mod2D289( i );
            	float3 p = permute( permute( i.y + float3( 0.0, i1.y, 1.0 ) ) + i.x + float3( 0.0, i1.x, 1.0 ) );
            	float3 m = max( 0.5 - float3( dot( x0, x0 ), dot( x12.xy, x12.xy ), dot( x12.zw, x12.zw ) ), 0.0 );
            	m = m * m;
            	m = m * m;
            	float3 x = 2.0 * frac( p * C.www ) - 1.0;
            	float3 h = abs( x ) - 0.5;
            	float3 ox = floor( x + 0.5 );
            	float3 a0 = x - ox;
            	m *= 1.79284291400159 - 0.85373472095314 * ( a0 * a0 + h * h );
            	float3 g;
            	g.x = a0.x * x0.x + h.x * x0.y;
            	g.yz = a0.yz * x12.xz + h.yz * x12.yw;
            	return 130.0 * dot( m, g );
            }
            

            
            v2f vert(appdata_t v )
            {
                v2f OUT;
                UNITY_SETUP_INSTANCE_ID(v);
                UNITY_INITIALIZE_VERTEX_OUTPUT_STEREO(OUT);

                float4 ase_clipPos = UnityObjectToClipPos(v.vertex);
                float4 screenPos = ComputeScreenPos(ase_clipPos);
                OUT.ase_texcoord3 = screenPos;
                

                v.vertex.xyz +=  float3( 0, 0, 0 ) ;

                float4 vPosition = UnityObjectToClipPos(v.vertex);
                OUT.worldPosition = v.vertex;
                OUT.vertex = vPosition;

                float2 pixelSize = vPosition.w;
                pixelSize /= float2(1, 1) * abs(mul((float2x2)UNITY_MATRIX_P, _ScreenParams.xy));

                float4 clampedRect = clamp(_ClipRect, -2e10, 2e10);
                float2 maskUV = (v.vertex.xy - clampedRect.xy) / (clampedRect.zw - clampedRect.xy);
                OUT.texcoord = v.texcoord;
                OUT.mask = float4(v.vertex.xy * 2 - clampedRect.xy - clampedRect.zw, 0.25 / (0.25 * half2(_UIMaskSoftnessX, _UIMaskSoftnessY) + abs(pixelSize.xy)));

                OUT.color = v.color * _Color;
                return OUT;
            }

            fixed4 frag(v2f IN ) : SV_Target
            {
                //Round up the alpha color coming from the interpolator (to 1.0/256.0 steps)
                //The incoming alpha could have numerical instability, which makes it very sensible to
                //HDR color transparency blend, when it blends with the world's texture.
                const half alphaPrecision = half(0xff);
                const half invAlphaPrecision = half(1.0/alphaPrecision);
                IN.color.a = round(IN.color.a * alphaPrecision)*invAlphaPrecision;

                float time99 = _Time.y;
                float2 voronoiSmoothId99 = 0;
                float voronoiSmooth99 = 0.0;
                float4 screenPos = IN.ase_texcoord3;
                float4 ase_screenPosNorm = screenPos / screenPos.w;
                ase_screenPosNorm.z = ( UNITY_NEAR_CLIP_VALUE >= 0 ) ? ase_screenPosNorm.z : ase_screenPosNorm.z * 0.5 + 0.5;
                float4 baseTexCoord140 = ase_screenPosNorm;
                float2 coords99 = ( ( baseTexCoord140 + float4( 0.12,0.34,0,0 ) ) * float4( 1,1,0,0 ) ).xy * _Float0;
                float2 id99 = 0;
                float2 uv99 = 0;
                float fade99 = 0.5;
                float voroi99 = 0;
                float rest99 = 0;
                for( int it99 = 0; it99 <8; it99++ ){
                voroi99 += fade99 * voronoi99( coords99, time99, id99, uv99, voronoiSmooth99,voronoiSmoothId99 );
                rest99 += fade99;
                coords99 *= 2;
                fade99 *= 0.5;
                }//Voronoi99
                voroi99 /= rest99;
                float time100 = _Time.y;
                float2 voronoiSmoothId100 = 0;
                float voronoiSmooth100 = 0.0;
                float2 coords100 = baseTexCoord140.xy * _Float0;
                float2 id100 = 0;
                float2 uv100 = 0;
                float fade100 = 0.5;
                float voroi100 = 0;
                float rest100 = 0;
                for( int it100 = 0; it100 <8; it100++ ){
                voroi100 += fade100 * voronoi100( coords100, time100, id100, uv100, voronoiSmooth100,voronoiSmoothId100 );
                rest100 += fade100;
                coords100 *= 2;
                fade100 *= 0.5;
                }//Voronoi100
                voroi100 /= rest100;
                float time101 = _Time.y;
                float2 voronoiSmoothId101 = 0;
                float voronoiSmooth101 = 0.0;
                float2 coords101 = ( ( baseTexCoord140 + float4( 0.67,0.19,0,0 ) ) * float4( 1.13,1.13,0,0 ) ).xy * _Float0;
                float2 id101 = 0;
                float2 uv101 = 0;
                float fade101 = 0.5;
                float voroi101 = 0;
                float rest101 = 0;
                for( int it101 = 0; it101 <4; it101++ ){
                voroi101 += fade101 * voronoi101( coords101, time101, id101, uv101, voronoiSmooth101,voronoiSmoothId101 );
                rest101 += fade101;
                coords101 *= 2;
                fade101 *= 0.5;
                }//Voronoi101
                voroi101 /= rest101;
                float4 appendResult97 = (float4(voroi99 , voroi100 , voroi101 , 1.0));
                float div130=256.0/float(3);
                float4 posterize130 = ( floor( ( saturate( ( ( appendResult97 * 3.0 ) - float4( float3(0.7,0.6,0.5) , 0.0 ) ) ) * 6.0 ) * div130 ) / div130 );
                float4 break126 = saturate( posterize130 );
                float4 appendResult127 = (float4(break126.r , break126.g , break126.b , 1.0));
                float4 despairColors137 = appendResult127;
                float simplePerlin2D164 = snoise( baseTexCoord140.xy*16.0 );
                simplePerlin2D164 = simplePerlin2D164*0.5 + 0.5;
                float2 panner174 = ( 1.0 * _Time.y * float2( 0.05,0.05 ) + baseTexCoord140.xy);
                float simplePerlin2D170 = snoise( panner174*12.0 );
                simplePerlin2D170 = simplePerlin2D170*0.5 + 0.5;
                float temp_output_175_0 = ( 1.0 - min( step( ( simplePerlin2D164 * 6.0 ) , 3.0 ) , step( ( simplePerlin2D170 * 8.0 ) , 3.0 ) ) );
                float4 appendResult177 = (float4(temp_output_175_0 , temp_output_175_0 , temp_output_175_0 , 1.0));
                

                half4 color = ( despairColors137 * appendResult177 );

                #ifdef UNITY_UI_CLIP_RECT
                half2 m = saturate((_ClipRect.zw - _ClipRect.xy - abs(IN.mask.xy)) * IN.mask.zw);
                color.a *= m.x * m.y;
                #endif

                #ifdef UNITY_UI_ALPHACLIP
                clip (color.a - 0.001);
                #endif

                color.rgb *= color.a;

                return color;
            }
        ENDCG
        }
    }
    CustomEditor "ASEMaterialInspector"
	
	Fallback Off
}
/*ASEBEGIN
Version=19105
Node;AmplifyShaderEditor.CommentaryNode;143;-1622.552,-2318.124;Inherit;False;1501.119;1232.76;horribleColors;23;141;137;127;126;125;130;122;123;124;120;97;101;100;99;136;98;111;109;118;119;160;161;162;;1,1,1,1;0;0
Node;AmplifyShaderEditor.CommentaryNode;142;-2297.304,-1050.346;Inherit;False;389.1559;310.1061;texCoord;2;140;113;;1,1,1,1;0;0
Node;AmplifyShaderEditor.VoronoiNode;99;-915.5557,-2077.132;Inherit;False;0;0;1;0;8;False;1;False;True;False;4;0;FLOAT2;0,0;False;1;FLOAT;0;False;2;FLOAT;1;False;3;FLOAT;0;False;3;FLOAT;0;FLOAT2;1;FLOAT2;2
Node;AmplifyShaderEditor.VoronoiNode;101;-915.5747,-1806.809;Inherit;False;0;0;1;0;4;False;1;False;True;False;4;0;FLOAT2;0,0;False;1;FLOAT;80;False;2;FLOAT;1;False;3;FLOAT;0;False;3;FLOAT;0;FLOAT2;1;FLOAT2;2
Node;AmplifyShaderEditor.SaturateNode;125;-440.9973,-1464.225;Inherit;False;1;0;COLOR;0,0,0,0;False;1;COLOR;0
Node;AmplifyShaderEditor.DynamicAppendNode;127;-297.5983,-1381.582;Inherit;False;COLOR;4;0;FLOAT;0;False;1;FLOAT;0;False;2;FLOAT;0;False;3;FLOAT;1;False;1;COLOR;0
Node;AmplifyShaderEditor.RegisterLocalVarNode;137;-362.7449,-1231.448;Inherit;False;despairColors;-1;True;1;0;COLOR;0,0,0,0;False;1;COLOR;0
Node;AmplifyShaderEditor.ScreenPosInputsNode;113;-2284.689,-981.6753;Float;False;0;False;0;5;FLOAT4;0;FLOAT;1;FLOAT;2;FLOAT;3;FLOAT;4
Node;AmplifyShaderEditor.RegisterLocalVarNode;140;-2109.865,-874.017;Inherit;False;baseTexCoord;-1;True;1;0;FLOAT4;0,0,0,0;False;1;FLOAT4;0
Node;AmplifyShaderEditor.BreakToComponentsNode;126;-435.5906,-1376.798;Inherit;False;COLOR;1;0;COLOR;0,0,0,0;False;16;FLOAT;0;FLOAT;1;FLOAT;2;FLOAT;3;FLOAT;4;FLOAT;5;FLOAT;6;FLOAT;7;FLOAT;8;FLOAT;9;FLOAT;10;FLOAT;11;FLOAT;12;FLOAT;13;FLOAT;14;FLOAT;15
Node;AmplifyShaderEditor.RangedFloatNode;98;-1436.088,-1837.566;Inherit;False;Property;_Float0;Float 0;0;0;Create;True;0;0;0;False;0;False;0.1;12;0;100;0;1;FLOAT;0
Node;AmplifyShaderEditor.VoronoiNode;100;-926.2349,-1944.135;Inherit;False;0;0;1;0;8;False;1;False;True;False;4;0;FLOAT2;0,0;False;1;FLOAT;0;False;2;FLOAT;1;False;3;FLOAT;0;False;3;FLOAT;0;FLOAT2;1;FLOAT2;2
Node;AmplifyShaderEditor.SimpleMultiplyOpNode;118;-1202.365,-1733.707;Inherit;False;2;2;0;FLOAT4;0,0,0,0;False;1;FLOAT4;1.13,1.13,0,0;False;1;FLOAT4;0
Node;AmplifyShaderEditor.SimpleAddOpNode;109;-1331.897,-1742.478;Inherit;False;2;2;0;FLOAT4;0,0,0,0;False;1;FLOAT4;0.67,0.19,0,0;False;1;FLOAT4;0
Node;AmplifyShaderEditor.SimpleAddOpNode;111;-1343.468,-2077.42;Inherit;False;2;2;0;FLOAT4;0,0,0,0;False;1;FLOAT4;0.12,0.34,0,0;False;1;FLOAT4;0
Node;AmplifyShaderEditor.SimpleMultiplyOpNode;119;-1194.276,-2041.534;Inherit;False;2;2;0;FLOAT4;0,0,0,0;False;1;FLOAT4;1,1,0,0;False;1;FLOAT4;0
Node;AmplifyShaderEditor.GetLocalVarNode;141;-1556.866,-1966.513;Inherit;False;140;baseTexCoord;1;0;OBJECT;;False;1;FLOAT4;0
Node;AmplifyShaderEditor.SaturateNode;124;-492.6729,-1768.72;Inherit;False;1;0;COLOR;0,0,0,0;False;1;COLOR;0
Node;AmplifyShaderEditor.SimpleMultiplyOpNode;160;-521.3491,-2053.891;Inherit;False;2;2;0;COLOR;0,0,0,0;False;1;FLOAT;0;False;1;COLOR;0
Node;AmplifyShaderEditor.RangedFloatNode;161;-707.3491,-1813.891;Inherit;False;Constant;_Float3;Float 3;1;0;Create;True;0;0;0;False;0;False;3;0;0;0;0;1;FLOAT;0
Node;AmplifyShaderEditor.DynamicAppendNode;97;-694.1661,-2093.139;Inherit;False;COLOR;4;0;FLOAT;0;False;1;FLOAT;0;False;2;FLOAT;0;False;3;FLOAT;1;False;1;COLOR;0
Node;AmplifyShaderEditor.SimpleMultiplyOpNode;122;-557.0533,-1661.548;Inherit;False;2;2;0;COLOR;0,0,0,0;False;1;FLOAT;0;False;1;COLOR;0
Node;AmplifyShaderEditor.RangedFloatNode;123;-741.5085,-1475.185;Inherit;False;Constant;_Float2;Float 1;1;0;Create;True;0;0;0;False;0;False;6;0;0;0;0;1;FLOAT;0
Node;AmplifyShaderEditor.SimpleSubtractOpNode;120;-407.3311,-1933.256;Inherit;False;2;0;COLOR;0,0,0,0;False;1;FLOAT3;0,0,0;False;1;COLOR;0
Node;AmplifyShaderEditor.GetLocalVarNode;150;-1019.165,-786.0278;Inherit;False;137;despairColors;1;0;OBJECT;;False;1;COLOR;0
Node;AmplifyShaderEditor.GetLocalVarNode;166;-1339.829,-576.0341;Inherit;False;140;baseTexCoord;1;0;OBJECT;;False;1;FLOAT4;0
Node;AmplifyShaderEditor.NoiseGeneratorNode;164;-1108.991,-580.9316;Inherit;False;Simplex2D;True;False;2;0;FLOAT2;0,0;False;1;FLOAT;16;False;1;FLOAT;0
Node;AmplifyShaderEditor.StepOpNode;165;-896.1272,-448.7326;Inherit;False;2;0;FLOAT;0;False;1;FLOAT;3;False;1;FLOAT;0
Node;AmplifyShaderEditor.SimpleMinOpNode;173;-692.7505,-467.8586;Inherit;False;2;0;FLOAT;0;False;1;FLOAT;0;False;1;FLOAT;0
Node;AmplifyShaderEditor.NoiseGeneratorNode;170;-1136.079,-417.8033;Inherit;False;Simplex2D;True;False;2;0;FLOAT2;0,0;False;1;FLOAT;12;False;1;FLOAT;0
Node;AmplifyShaderEditor.GetLocalVarNode;169;-1518.917,-406.9059;Inherit;False;140;baseTexCoord;1;0;OBJECT;;False;1;FLOAT4;0
Node;AmplifyShaderEditor.PannerNode;174;-1320.262,-358.3237;Inherit;False;3;0;FLOAT2;0,0;False;2;FLOAT2;0.05,0.05;False;1;FLOAT;1;False;1;FLOAT2;0
Node;AmplifyShaderEditor.StepOpNode;172;-876.2153,-213.6043;Inherit;False;2;0;FLOAT;0;False;1;FLOAT;3;False;1;FLOAT;0
Node;AmplifyShaderEditor.SimpleMultiplyOpNode;171;-908.6495,-362.8859;Inherit;False;2;2;0;FLOAT;0;False;1;FLOAT;8;False;1;FLOAT;0
Node;AmplifyShaderEditor.SimpleMultiplyOpNode;168;-885.1749,-563.6675;Inherit;False;2;2;0;FLOAT;0;False;1;FLOAT;6;False;1;FLOAT;0
Node;AmplifyShaderEditor.OneMinusNode;175;-565.262,-455.3237;Inherit;False;1;0;FLOAT;0;False;1;FLOAT;0
Node;AmplifyShaderEditor.TemplateMultiPassMasterNode;1;-136.3253,-563.0409;Float;False;True;-1;2;ASEMaterialInspector;0;3;AlonWoof/Amy/DespairBarShader;5056123faa0c79b47ab6ad7e8bf059a4;True;Default;0;0;Default;2;False;True;3;1;False;;10;False;;0;1;False;;0;False;;False;False;False;False;False;False;False;False;False;False;False;False;True;2;False;;False;True;True;True;True;True;0;True;_ColorMask;False;False;False;False;False;False;False;True;True;0;True;_Stencil;255;True;_StencilReadMask;255;True;_StencilWriteMask;0;True;_StencilComp;0;True;_StencilOp;0;False;;0;False;;0;False;;0;False;;0;False;;0;False;;False;True;2;False;;True;0;True;unity_GUIZTestMode;False;True;5;Queue=Transparent=Queue=0;IgnoreProjector=True;RenderType=Transparent=RenderType;PreviewType=Plane;CanUseSpriteAtlas=True;False;False;0;False;False;False;False;False;False;False;False;False;False;False;False;False;False;False;False;False;False;False;False;False;False;False;False;False;False;False;False;False;False;True;2;False;0;;0;0;Standard;0;0;1;True;False;;False;0
Node;AmplifyShaderEditor.SimpleMultiplyOpNode;176;-258.262,-533.3237;Inherit;False;2;2;0;COLOR;0,0,0,0;False;1;COLOR;0,0,0,0;False;1;COLOR;0
Node;AmplifyShaderEditor.DynamicAppendNode;177;-428.262,-335.3237;Inherit;False;COLOR;4;0;FLOAT;0;False;1;FLOAT;0;False;2;FLOAT;0;False;3;FLOAT;1;False;1;COLOR;0
Node;AmplifyShaderEditor.SimpleTimeNode;136;-1293.936,-1559.169;Inherit;False;1;0;FLOAT;1;False;1;FLOAT;0
Node;AmplifyShaderEditor.PosterizeNode;130;-409.547,-1642.629;Inherit;False;3;2;1;COLOR;0,0,0,0;False;0;INT;3;False;1;COLOR;0
Node;AmplifyShaderEditor.Vector3Node;162;-924.6852,-1639.343;Inherit;False;Constant;_Vector0;Vector 0;1;0;Create;True;0;0;0;False;0;False;0.7,0.6,0.5;0,0,0;0;4;FLOAT3;0;FLOAT;1;FLOAT;2;FLOAT;3
WireConnection;99;0;119;0
WireConnection;99;1;136;0
WireConnection;99;2;98;0
WireConnection;101;0;118;0
WireConnection;101;1;136;0
WireConnection;101;2;98;0
WireConnection;125;0;130;0
WireConnection;127;0;126;0
WireConnection;127;1;126;1
WireConnection;127;2;126;2
WireConnection;137;0;127;0
WireConnection;140;0;113;0
WireConnection;126;0;125;0
WireConnection;100;0;141;0
WireConnection;100;1;136;0
WireConnection;100;2;98;0
WireConnection;118;0;109;0
WireConnection;109;0;141;0
WireConnection;111;0;141;0
WireConnection;119;0;111;0
WireConnection;124;0;120;0
WireConnection;160;0;97;0
WireConnection;160;1;161;0
WireConnection;97;0;99;0
WireConnection;97;1;100;0
WireConnection;97;2;101;0
WireConnection;122;0;124;0
WireConnection;122;1;123;0
WireConnection;120;0;160;0
WireConnection;120;1;162;0
WireConnection;164;0;166;0
WireConnection;165;0;168;0
WireConnection;173;0;165;0
WireConnection;173;1;172;0
WireConnection;170;0;174;0
WireConnection;174;0;169;0
WireConnection;172;0;171;0
WireConnection;171;0;170;0
WireConnection;168;0;164;0
WireConnection;175;0;173;0
WireConnection;1;0;176;0
WireConnection;176;0;150;0
WireConnection;176;1;177;0
WireConnection;177;0;175;0
WireConnection;177;1;175;0
WireConnection;177;2;175;0
WireConnection;130;1;122;0
ASEEND*/
//CHKSM=CB44ED37CCA7C0C62555B223D36CCCDCCC320EAC