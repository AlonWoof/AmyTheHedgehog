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

        _TextureSample0("Texture Sample 0", 2D) = "gray" {}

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

            uniform sampler2D _TextureSample0;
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
            
            		float2 voronoihash172( float2 p )
            		{
            			
            			p = float2( dot( p, float2( 127.1, 311.7 ) ), dot( p, float2( 269.5, 183.3 ) ) );
            			return frac( sin( p ) *43758.5453);
            		}
            
            		float voronoi172( float2 v, float time, inout float2 id, inout float2 mr, float smoothness, inout float2 smoothId )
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
            			 		float2 o = voronoihash172( n + g );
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
                float2 coords99 = ( ( baseTexCoord140 + float4( 0.12,0.34,0,0 ) ) * float4( 1,1,0,0 ) ).xy * 15.0;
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
                float2 coords100 = baseTexCoord140.xy * 15.0;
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
                float2 coords101 = ( ( baseTexCoord140 + float4( 0.67,0.19,0,0 ) ) * float4( 1.13,1.13,0,0 ) ).xy * 15.0;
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
                float4 posterize130 = ( floor( ( saturate( ( ( appendResult97 * 3.0 ) - float4( float3(0.35,0.45,0.65) , 0.0 ) ) ) * 6.0 ) * div130 ) / div130 );
                float temp_output_4_0_g1 = 3.0;
                float temp_output_5_0_g1 = 3.0;
                float2 appendResult7_g1 = (float2(temp_output_4_0_g1 , temp_output_5_0_g1));
                float totalFrames39_g1 = ( temp_output_4_0_g1 * temp_output_5_0_g1 );
                float2 appendResult8_g1 = (float2(totalFrames39_g1 , temp_output_5_0_g1));
                float mulTime231 = _Time.y * 8.0;
                float clampResult42_g1 = clamp( 0.0 , 0.0001 , ( totalFrames39_g1 - 1.0 ) );
                float temp_output_35_0_g1 = frac( ( ( mulTime231 + clampResult42_g1 ) / totalFrames39_g1 ) );
                float2 appendResult29_g1 = (float2(temp_output_35_0_g1 , ( 1.0 - temp_output_35_0_g1 )));
                float2 temp_output_15_0_g1 = ( ( ( baseTexCoord140 * float4( 9,16,0,0 ) ).xy / appendResult7_g1 ) + ( floor( ( appendResult8_g1 * appendResult29_g1 ) ) / appendResult7_g1 ) );
                float4 blendOpSrc228 = saturate( posterize130 );
                float4 blendOpDest228 = tex2D( _TextureSample0, temp_output_15_0_g1 );
                float2 texCoord197 = IN.texcoord.xy * float2( 1,1 ) + float2( 0,0 );
                float smoothstepResult201 = smoothstep( 1.0 , 0.2 , ( abs( ( 0.0 - ( 1.0 - texCoord197.x ) ) ) * 1.0 ));
                float2 texCoord163 = IN.texcoord.xy * float2( 1,1 ) + float2( 0,0 );
                float smoothstepResult194 = smoothstep( 1.0 , 0.1 , ( abs( ( texCoord163.y - 0.5 ) ) * 2.0 ));
                float time172 = _Time.y;
                float2 voronoiSmoothId172 = 0;
                float voronoiSmooth172 = 0.0;
                float2 coords172 = baseTexCoord140.xy * 20.0;
                float2 id172 = 0;
                float2 uv172 = 0;
                float fade172 = 0.5;
                float voroi172 = 0;
                float rest172 = 0;
                for( int it172 = 0; it172 <4; it172++ ){
                voroi172 += fade172 * voronoi172( coords172, time172, id172, uv172, voronoiSmooth172,voronoiSmoothId172 );
                rest172 += fade172;
                coords172 *= 2;
                fade172 *= 0.5;
                }//Voronoi172
                voroi172 /= rest172;
                float temp_output_167_0 = ( ( ( 1.0 - texCoord163.x ) * 1.2 ) - ( voroi172 * 0.25 ) );
                float smoothstepResult187 = smoothstep( 0.0 , 0.14 , temp_output_167_0);
                float darkEdges188 = ( ( smoothstepResult201 * smoothstepResult194 ) * smoothstepResult187 );
                float4 break126 = ( ( saturate( (( blendOpDest228 > 0.5 ) ? ( 1.0 - 2.0 * ( 1.0 - blendOpDest228 ) * ( 1.0 - blendOpSrc228 ) ) : ( 2.0 * blendOpDest228 * blendOpSrc228 ) ) )) * darkEdges188 );
                float4 appendResult127 = (float4(break126.r , break126.g , break126.b , 1.0));
                float smoothstepResult171 = smoothstep( 0.01 , 0.06 , temp_output_167_0);
                float finalAlpha168 = smoothstepResult171;
                float4 despairColors137 = ( appendResult127 * finalAlpha168 );
                

                half4 color = despairColors137;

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
Node;AmplifyShaderEditor.CommentaryNode;143;-1646.829,-2318.124;Inherit;False;1525.396;1254.003;horribleColors;28;97;160;161;162;130;136;120;123;122;124;141;119;111;109;118;100;98;126;125;101;99;164;169;189;190;221;230;233;;1,1,1,1;0;0
Node;AmplifyShaderEditor.CommentaryNode;142;-2297.304,-1050.346;Inherit;False;389.1559;310.1061;texCoord;2;140;113;;1,1,1,1;0;0
Node;AmplifyShaderEditor.VoronoiNode;101;-915.5747,-1806.809;Inherit;False;0;0;1;0;4;False;1;False;True;False;4;0;FLOAT2;0,0;False;1;FLOAT;80;False;2;FLOAT;1;False;3;FLOAT;0;False;3;FLOAT;0;FLOAT2;1;FLOAT2;2
Node;AmplifyShaderEditor.ScreenPosInputsNode;113;-2284.689,-981.6753;Float;False;0;False;0;5;FLOAT4;0;FLOAT;1;FLOAT;2;FLOAT;3;FLOAT;4
Node;AmplifyShaderEditor.RegisterLocalVarNode;140;-2109.865,-874.017;Inherit;False;baseTexCoord;-1;True;1;0;FLOAT4;0,0,0,0;False;1;FLOAT4;0
Node;AmplifyShaderEditor.SaturateNode;124;-492.6729,-1768.72;Inherit;False;1;0;COLOR;0,0,0,0;False;1;COLOR;0
Node;AmplifyShaderEditor.SimpleMultiplyOpNode;122;-557.0533,-1661.548;Inherit;False;2;2;0;COLOR;0,0,0,0;False;1;FLOAT;0;False;1;COLOR;0
Node;AmplifyShaderEditor.SimpleSubtractOpNode;120;-407.3311,-1933.256;Inherit;False;2;0;COLOR;0,0,0,0;False;1;FLOAT3;0,0,0;False;1;COLOR;0
Node;AmplifyShaderEditor.PosterizeNode;130;-409.547,-1642.629;Inherit;False;3;2;1;COLOR;0,0,0,0;False;0;INT;3;False;1;COLOR;0
Node;AmplifyShaderEditor.Vector3Node;162;-924.6852,-1639.343;Inherit;False;Constant;_Vector0;Vector 0;1;0;Create;True;0;0;0;False;0;False;0.35,0.45,0.65;0,0,0;0;4;FLOAT3;0;FLOAT;1;FLOAT;2;FLOAT;3
Node;AmplifyShaderEditor.RangedFloatNode;161;-578.3491,-1824.891;Inherit;False;Constant;_Float3;Float 3;1;0;Create;True;0;0;0;False;0;False;3;0;0;0;0;1;FLOAT;0
Node;AmplifyShaderEditor.SimpleMultiplyOpNode;160;-379.3491,-2014.891;Inherit;False;2;2;0;COLOR;0,0,0,0;False;1;FLOAT;0;False;1;COLOR;0
Node;AmplifyShaderEditor.DynamicAppendNode;97;-557.1661,-2036.139;Inherit;False;COLOR;4;0;FLOAT;0;False;1;FLOAT;0;False;2;FLOAT;0;False;3;FLOAT;1;False;1;COLOR;0
Node;AmplifyShaderEditor.SimpleSubtractOpNode;167;-309.7598,-2565.539;Inherit;False;2;0;FLOAT;0;False;1;FLOAT;0;False;1;FLOAT;0
Node;AmplifyShaderEditor.VoronoiNode;100;-926.2349,-1944.135;Inherit;False;0;0;1;0;8;False;1;False;True;False;4;0;FLOAT2;0,0;False;1;FLOAT;0;False;2;FLOAT;1;False;3;FLOAT;0;False;3;FLOAT;0;FLOAT2;1;FLOAT2;2
Node;AmplifyShaderEditor.VoronoiNode;99;-926.5557,-2104.132;Inherit;False;0;0;1;0;8;False;1;False;True;False;4;0;FLOAT2;0,0;False;1;FLOAT;0;False;2;FLOAT;1;False;3;FLOAT;0;False;3;FLOAT;0;FLOAT2;1;FLOAT2;2
Node;AmplifyShaderEditor.SimpleTimeNode;136;-1293.936,-1559.169;Inherit;False;1;0;FLOAT;1;False;1;FLOAT;0
Node;AmplifyShaderEditor.SimpleTimeNode;181;-1240.074,-2441.124;Inherit;False;1;0;FLOAT;1;False;1;FLOAT;0
Node;AmplifyShaderEditor.OneMinusNode;170;-620.4789,-2620.537;Inherit;False;1;0;FLOAT;0;False;1;FLOAT;0
Node;AmplifyShaderEditor.GetLocalVarNode;150;-9.985114,-2302.076;Inherit;False;137;despairColors;1;0;OBJECT;;False;1;COLOR;0
Node;AmplifyShaderEditor.TemplateMultiPassMasterNode;1;268.3056,-2377.229;Float;False;True;-1;2;ASEMaterialInspector;0;3;AlonWoof/Amy/DespairBarShader;5056123faa0c79b47ab6ad7e8bf059a4;True;Default;0;0;Default;2;False;True;3;1;False;;10;False;;0;1;False;;0;False;;False;False;False;False;False;False;False;False;False;False;False;False;True;2;False;;False;True;True;True;True;True;0;True;_ColorMask;False;False;False;False;False;False;False;True;True;0;True;_Stencil;255;True;_StencilReadMask;255;True;_StencilWriteMask;0;True;_StencilComp;0;True;_StencilOp;0;False;;0;False;;0;False;;0;False;;0;False;;0;False;;False;True;2;False;;True;0;True;unity_GUIZTestMode;False;True;5;Queue=Transparent=Queue=0;IgnoreProjector=True;RenderType=Transparent=RenderType;PreviewType=Plane;CanUseSpriteAtlas=True;False;False;0;False;False;False;False;False;False;False;False;False;False;False;False;False;False;False;False;False;False;False;False;False;False;False;False;False;False;False;False;False;False;True;2;False;0;;0;0;Standard;0;0;1;True;False;;False;0
Node;AmplifyShaderEditor.SimpleMultiplyOpNode;182;-438.0742,-2634.124;Inherit;False;2;2;0;FLOAT;0;False;1;FLOAT;1.2;False;1;FLOAT;0
Node;AmplifyShaderEditor.SimpleMultiplyOpNode;183;-521.0742,-2476.124;Inherit;False;2;2;0;FLOAT;0;False;1;FLOAT;0.25;False;1;FLOAT;0
Node;AmplifyShaderEditor.RegisterLocalVarNode;168;235.9864,-2527.426;Inherit;False;finalAlpha;-1;True;1;0;FLOAT;0;False;1;FLOAT;0
Node;AmplifyShaderEditor.AbsOpNode;192;-567.0454,-2855.568;Inherit;False;1;0;FLOAT;0;False;1;FLOAT;0
Node;AmplifyShaderEditor.SimpleSubtractOpNode;191;-702.6894,-2931.238;Inherit;False;2;0;FLOAT;0;False;1;FLOAT;0.5;False;1;FLOAT;0
Node;AmplifyShaderEditor.SimpleMultiplyOpNode;193;-450.7489,-2868.526;Inherit;False;2;2;0;FLOAT;0;False;1;FLOAT;2;False;1;FLOAT;0
Node;AmplifyShaderEditor.SmoothstepOpNode;194;-306.1472,-2897.145;Inherit;False;3;0;FLOAT;0;False;1;FLOAT;1;False;2;FLOAT;0.1;False;1;FLOAT;0
Node;AmplifyShaderEditor.TextureCoordinatesNode;197;-1092.39,-3087.744;Inherit;False;0;-1;2;3;2;SAMPLER2D;;False;0;FLOAT2;1,1;False;1;FLOAT2;0,0;False;5;FLOAT2;0;FLOAT;1;FLOAT;2;FLOAT;3;FLOAT;4
Node;AmplifyShaderEditor.OneMinusNode;203;-808.2717,-3128.136;Inherit;False;1;0;FLOAT;0;False;1;FLOAT;0
Node;AmplifyShaderEditor.SimpleSubtractOpNode;199;-648.4177,-3133.19;Inherit;False;2;0;FLOAT;0;False;1;FLOAT;0.5;False;1;FLOAT;0
Node;AmplifyShaderEditor.AbsOpNode;198;-523.7738,-3162.52;Inherit;False;1;0;FLOAT;0;False;1;FLOAT;0
Node;AmplifyShaderEditor.SimpleMultiplyOpNode;200;-396.4772,-3070.478;Inherit;False;2;2;0;FLOAT;0;False;1;FLOAT;1;False;1;FLOAT;0
Node;AmplifyShaderEditor.SmoothstepOpNode;201;-251.8754,-3099.097;Inherit;False;3;0;FLOAT;0;False;1;FLOAT;1;False;2;FLOAT;0.2;False;1;FLOAT;0
Node;AmplifyShaderEditor.TextureCoordinatesNode;163;-954.9367,-2838.931;Inherit;False;0;-1;2;3;2;SAMPLER2D;;False;0;FLOAT2;1,1;False;1;FLOAT2;0,0;False;5;FLOAT2;0;FLOAT;1;FLOAT;2;FLOAT;3;FLOAT;4
Node;AmplifyShaderEditor.RegisterLocalVarNode;188;537.6057,-2745.255;Inherit;False;darkEdges;-1;True;1;0;FLOAT;0;False;1;FLOAT;0
Node;AmplifyShaderEditor.CommentaryNode;204;-3501.931,-2947.438;Inherit;False;1155.334;944.0067;View-Aligned;16;220;219;218;217;216;215;214;213;212;211;210;209;208;207;206;205;;1,1,1,1;0;0
Node;AmplifyShaderEditor.WorldPosInputsNode;205;-3484.827,-2833.228;Inherit;False;0;4;FLOAT3;0;FLOAT;1;FLOAT;2;FLOAT;3
Node;AmplifyShaderEditor.SimpleSubtractOpNode;206;-2843.395,-2591.178;Inherit;False;2;0;FLOAT2;0,0;False;1;FLOAT2;0,0;False;1;FLOAT2;0
Node;AmplifyShaderEditor.TransformPositionNode;207;-3462.593,-2486.888;Inherit;False;Object;View;False;Fast;True;1;0;FLOAT3;0,0,0;False;4;FLOAT3;0;FLOAT;1;FLOAT;2;FLOAT;3
Node;AmplifyShaderEditor.TransformPositionNode;208;-3454.724,-2672.943;Inherit;False;World;View;False;Fast;True;1;0;FLOAT3;0,0,0;False;4;FLOAT3;0;FLOAT;1;FLOAT;2;FLOAT;3
Node;AmplifyShaderEditor.ComponentMaskNode;209;-3206.951,-2702.083;Inherit;False;True;True;False;True;1;0;FLOAT3;0,0,0;False;1;FLOAT2;0
Node;AmplifyShaderEditor.SimpleDivideOpNode;210;-3006.566,-2644.59;Inherit;False;2;0;FLOAT2;0,0;False;1;FLOAT;0;False;1;FLOAT2;0
Node;AmplifyShaderEditor.ComponentMaskNode;211;-3237.594,-2501.078;Inherit;False;True;True;False;True;1;0;FLOAT3;0,0,0;False;1;FLOAT2;0
Node;AmplifyShaderEditor.SimpleDivideOpNode;212;-3048.309,-2454.686;Inherit;False;2;0;FLOAT2;0,0;False;1;FLOAT;0;False;1;FLOAT2;0
Node;AmplifyShaderEditor.AbsOpNode;213;-3180.309,-2629.686;Inherit;False;1;0;FLOAT;0;False;1;FLOAT;0
Node;AmplifyShaderEditor.AbsOpNode;214;-3206.309,-2412.686;Inherit;False;1;0;FLOAT;0;False;1;FLOAT;0
Node;AmplifyShaderEditor.AbsOpNode;215;-3209.309,-2345.686;Inherit;False;1;0;FLOAT;0;False;1;FLOAT;0
Node;AmplifyShaderEditor.SimpleMultiplyOpNode;216;-2711.619,-2445.839;Inherit;False;2;2;0;FLOAT2;0,0;False;1;FLOAT;0;False;1;FLOAT2;0
Node;AmplifyShaderEditor.RangedFloatNode;217;-3085.395,-2226.179;Inherit;False;Constant;_overlayScale;overlayScale;11;0;Create;True;0;0;0;False;0;False;2;0;0;0;0;1;FLOAT;0
Node;AmplifyShaderEditor.SimpleMultiplyOpNode;218;-2876.309,-2452.686;Inherit;False;2;2;0;FLOAT2;0,0;False;1;FLOAT;0;False;1;FLOAT2;0
Node;AmplifyShaderEditor.RegisterLocalVarNode;219;-2668.694,-2158.825;Inherit;False;viewAlignedUV;-1;True;1;0;FLOAT2;0,0;False;1;FLOAT2;0
Node;AmplifyShaderEditor.SimpleAddOpNode;220;-2824.961,-2133.937;Inherit;False;2;2;0;FLOAT2;0,0;False;1;FLOAT2;0.5,0.5;False;1;FLOAT2;0
Node;AmplifyShaderEditor.SimpleAddOpNode;109;-1359.897,-1775.478;Inherit;False;2;2;0;FLOAT4;0,0,0,0;False;1;FLOAT4;0.67,0.19,0,0;False;1;FLOAT4;0
Node;AmplifyShaderEditor.SimpleMultiplyOpNode;118;-1198.365,-1754.707;Inherit;False;2;2;0;FLOAT4;0,0,0,0;False;1;FLOAT4;1.13,1.13,0,0;False;1;FLOAT4;0
Node;AmplifyShaderEditor.GetLocalVarNode;141;-1611.866,-2001.513;Inherit;False;219;viewAlignedUV;1;0;OBJECT;;False;1;FLOAT2;0
Node;AmplifyShaderEditor.GetLocalVarNode;221;-1632.379,-2080.946;Inherit;False;140;baseTexCoord;1;0;OBJECT;;False;1;FLOAT4;0
Node;AmplifyShaderEditor.SimpleMultiplyOpNode;119;-1161.276,-2085.534;Inherit;False;2;2;0;FLOAT4;0,0,0,0;False;1;FLOAT4;1,1,0,0;False;1;FLOAT4;0
Node;AmplifyShaderEditor.SimpleAddOpNode;111;-1334.468,-2150.42;Inherit;False;2;2;0;FLOAT4;0,0,0,0;False;1;FLOAT4;0.12,0.34,0,0;False;1;FLOAT4;0
Node;AmplifyShaderEditor.GetLocalVarNode;174;-1308.202,-2628.524;Inherit;False;219;viewAlignedUV;1;0;OBJECT;;False;1;FLOAT2;0
Node;AmplifyShaderEditor.GetLocalVarNode;222;-1327.128,-2726.867;Inherit;False;140;baseTexCoord;1;0;OBJECT;;False;1;FLOAT4;0
Node;AmplifyShaderEditor.RangedFloatNode;98;-1484.088,-1894.566;Inherit;False;Constant;_Float0;Float 0;0;0;Create;True;0;0;0;False;0;False;15;12;0;100;0;1;FLOAT;0
Node;AmplifyShaderEditor.RegisterLocalVarNode;164;-596.2027,-2181.235;Inherit;False;voronoiSave;-1;True;1;0;FLOAT;0;False;1;FLOAT;0
Node;AmplifyShaderEditor.SimpleMultiplyOpNode;196;216.7175,-2755.746;Inherit;False;2;2;0;FLOAT;0;False;1;FLOAT;0;False;1;FLOAT;0
Node;AmplifyShaderEditor.SimpleMultiplyOpNode;202;73.70025,-2927.07;Inherit;False;2;2;0;FLOAT;0;False;1;FLOAT;0;False;1;FLOAT;0
Node;AmplifyShaderEditor.VoronoiNode;172;-846.903,-2495.837;Inherit;False;0;0;1;0;4;False;1;False;True;False;4;0;FLOAT2;0,0;False;1;FLOAT;0;False;2;FLOAT;20;False;3;FLOAT;0;False;3;FLOAT;0;FLOAT2;1;FLOAT2;2
Node;AmplifyShaderEditor.SmoothstepOpNode;187;-91.90405,-2719.373;Inherit;False;3;0;FLOAT;0;False;1;FLOAT;0;False;2;FLOAT;0.14;False;1;FLOAT;0
Node;AmplifyShaderEditor.PosterizeNode;186;63.37561,-2471.462;Inherit;False;3;2;1;COLOR;0,0,0,0;False;0;INT;3;False;1;COLOR;0
Node;AmplifyShaderEditor.SmoothstepOpNode;171;-117.479,-2537.537;Inherit;False;3;0;FLOAT;0;False;1;FLOAT;0.01;False;2;FLOAT;0.06;False;1;FLOAT;0
Node;AmplifyShaderEditor.RangedFloatNode;123;-1013.508,-1463.185;Inherit;False;Constant;_Float2;Float 1;1;0;Create;True;0;0;0;False;0;False;6;0;0;0;0;1;FLOAT;0
Node;AmplifyShaderEditor.GetLocalVarNode;169;-178.2722,-1183.587;Inherit;False;168;finalAlpha;1;0;OBJECT;;False;1;FLOAT;0
Node;AmplifyShaderEditor.RegisterLocalVarNode;137;399.003,-1277.303;Inherit;False;despairColors;-1;True;1;0;COLOR;0,0,0,0;False;1;COLOR;0
Node;AmplifyShaderEditor.SimpleMultiplyOpNode;184;216.0176,-1254.656;Inherit;False;2;2;0;COLOR;0,0,0,0;False;1;FLOAT;0;False;1;COLOR;0
Node;AmplifyShaderEditor.BreakToComponentsNode;126;-136.8427,-1373.653;Inherit;False;COLOR;1;0;COLOR;0,0,0,0;False;16;FLOAT;0;FLOAT;1;FLOAT;2;FLOAT;3;FLOAT;4;FLOAT;5;FLOAT;6;FLOAT;7;FLOAT;8;FLOAT;9;FLOAT;10;FLOAT;11;FLOAT;12;FLOAT;13;FLOAT;14;FLOAT;15
Node;AmplifyShaderEditor.DynamicAppendNode;127;50.14958,-1358.437;Inherit;False;COLOR;4;0;FLOAT;0;False;1;FLOAT;0;False;2;FLOAT;0;False;3;FLOAT;1;False;1;COLOR;0
Node;AmplifyShaderEditor.SaturateNode;125;-568.9973,-1517.225;Inherit;False;1;0;COLOR;0,0,0,0;False;1;COLOR;0
Node;AmplifyShaderEditor.SimpleMultiplyOpNode;189;-282.1485,-1374.781;Inherit;False;2;2;0;COLOR;0,0,0,0;False;1;FLOAT;0;False;1;COLOR;0
Node;AmplifyShaderEditor.GetLocalVarNode;190;-529.7725,-1241.218;Inherit;False;188;darkEdges;1;0;OBJECT;;False;1;FLOAT;0
Node;AmplifyShaderEditor.BlendOpsNode;228;-334.5867,-1158.985;Inherit;False;Overlay;True;3;0;COLOR;0,0,0,0;False;1;COLOR;0,0,0,0;False;2;FLOAT;1;False;1;COLOR;0
Node;AmplifyShaderEditor.SamplerNode;229;-664.2924,-1099.491;Inherit;True;Property;_TextureSample0;Texture Sample 0;0;0;Create;True;0;0;0;False;0;False;-1;18dbff4e0c4bfb24e9eb58323fe6b52b;18dbff4e0c4bfb24e9eb58323fe6b52b;True;0;False;gray;Auto;False;Object;-1;Auto;Texture2D;8;0;SAMPLER2D;;False;1;FLOAT2;0,0;False;2;FLOAT;0;False;3;FLOAT2;0,0;False;4;FLOAT2;0,0;False;5;FLOAT;1;False;6;FLOAT;0;False;7;SAMPLERSTATE;;False;5;COLOR;0;FLOAT;1;FLOAT;2;FLOAT;3;FLOAT;4
Node;AmplifyShaderEditor.GetLocalVarNode;230;-1303.883,-1180.956;Inherit;False;140;baseTexCoord;1;0;OBJECT;;False;1;FLOAT4;0
Node;AmplifyShaderEditor.SimpleTimeNode;231;-1195.351,-1040.646;Inherit;False;1;0;FLOAT;8;False;1;FLOAT;0
Node;AmplifyShaderEditor.FunctionNode;232;-915.639,-1097.519;Inherit;False;Flipbook;-1;;1;53c2488c220f6564ca6c90721ee16673;2,71,0,68,0;8;51;SAMPLER2D;0.0;False;13;FLOAT2;0,0;False;4;FLOAT;3;False;5;FLOAT;3;False;24;FLOAT;0;False;2;FLOAT;0;False;55;FLOAT;0;False;70;FLOAT;0;False;5;COLOR;53;FLOAT2;0;FLOAT;47;FLOAT;48;FLOAT;62
Node;AmplifyShaderEditor.SimpleMultiplyOpNode;233;-1082.532,-1175.982;Inherit;False;2;2;0;FLOAT4;0,0,0,0;False;1;FLOAT4;9,16,0,0;False;1;FLOAT4;0
WireConnection;101;0;118;0
WireConnection;101;1;136;0
WireConnection;101;2;98;0
WireConnection;140;0;113;0
WireConnection;124;0;120;0
WireConnection;122;0;124;0
WireConnection;122;1;123;0
WireConnection;120;0;160;0
WireConnection;120;1;162;0
WireConnection;130;1;122;0
WireConnection;160;0;97;0
WireConnection;160;1;161;0
WireConnection;97;0;99;0
WireConnection;97;1;100;0
WireConnection;97;2;101;0
WireConnection;167;0;182;0
WireConnection;167;1;183;0
WireConnection;100;0;221;0
WireConnection;100;1;136;0
WireConnection;100;2;98;0
WireConnection;99;0;119;0
WireConnection;99;1;136;0
WireConnection;99;2;98;0
WireConnection;170;0;163;1
WireConnection;1;0;150;0
WireConnection;182;0;170;0
WireConnection;183;0;172;0
WireConnection;168;0;171;0
WireConnection;192;0;191;0
WireConnection;191;0;163;2
WireConnection;193;0;192;0
WireConnection;194;0;193;0
WireConnection;203;0;197;1
WireConnection;199;1;203;0
WireConnection;198;0;199;0
WireConnection;200;0;198;0
WireConnection;201;0;200;0
WireConnection;188;0;196;0
WireConnection;206;0;210;0
WireConnection;206;1;212;0
WireConnection;208;0;205;0
WireConnection;209;0;208;0
WireConnection;210;0;209;0
WireConnection;210;1;213;0
WireConnection;211;0;207;0
WireConnection;212;0;211;0
WireConnection;212;1;214;0
WireConnection;213;0;208;3
WireConnection;214;0;207;3
WireConnection;215;0;207;3
WireConnection;216;0;218;0
WireConnection;216;1;217;0
WireConnection;218;0;206;0
WireConnection;218;1;215;0
WireConnection;219;0;220;0
WireConnection;220;0;216;0
WireConnection;109;0;221;0
WireConnection;118;0;109;0
WireConnection;119;0;111;0
WireConnection;111;0;221;0
WireConnection;164;0;100;0
WireConnection;196;0;202;0
WireConnection;196;1;187;0
WireConnection;202;0;201;0
WireConnection;202;1;194;0
WireConnection;172;0;222;0
WireConnection;172;1;181;0
WireConnection;187;0;167;0
WireConnection;186;1;171;0
WireConnection;171;0;167;0
WireConnection;137;0;184;0
WireConnection;184;0;127;0
WireConnection;184;1;169;0
WireConnection;126;0;189;0
WireConnection;127;0;126;0
WireConnection;127;1;126;1
WireConnection;127;2;126;2
WireConnection;125;0;130;0
WireConnection;189;0;228;0
WireConnection;189;1;190;0
WireConnection;228;0;125;0
WireConnection;228;1;229;0
WireConnection;229;1;232;0
WireConnection;232;13;233;0
WireConnection;232;2;231;0
WireConnection;233;0;230;0
ASEEND*/
//CHKSM=36046C9B5AC2C995FB9E9A0D88EBB36068130A70