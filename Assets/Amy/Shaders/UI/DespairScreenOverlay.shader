// Made with Amplify Shader Editor v1.9.1.5
// Available at the Unity Asset Store - http://u3d.as/y3X 
Shader "AlonWoof/Amy/DespairOverlay"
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

        _CreepAmount("CreepAmount", Range( 0 , 1)) = 1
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

            uniform float _UnscaledTime;
            uniform sampler2D _TextureSample0;
            uniform float _CreepAmount;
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

                float Time277 = _UnscaledTime;
                float temp_output_280_0 = ( Time277 * 2.0 );
                float time99 = temp_output_280_0;
                float2 voronoiSmoothId99 = 0;
                float voronoiSmooth99 = 0.0;
                float4 screenPos = IN.ase_texcoord3;
                float4 ase_screenPosNorm = screenPos / screenPos.w;
                ase_screenPosNorm.z = ( UNITY_NEAR_CLIP_VALUE >= 0 ) ? ase_screenPosNorm.z : ase_screenPosNorm.z * 0.5 + 0.5;
                float2 baseTexCoord140 = (ase_screenPosNorm).xy;
                float2 coords99 = ( ( baseTexCoord140 + float2( 0.12,0.34 ) ) * float2( 1,1 ) ) * 15.0;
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
                float time100 = temp_output_280_0;
                float2 voronoiSmoothId100 = 0;
                float voronoiSmooth100 = 0.0;
                float2 coords100 = baseTexCoord140 * 15.0;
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
                float time101 = temp_output_280_0;
                float2 voronoiSmoothId101 = 0;
                float voronoiSmooth101 = 0.0;
                float2 coords101 = ( ( baseTexCoord140 + float2( 0.67,0.19 ) ) * float2( 1.13,1.13 ) ) * 15.0;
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
                float3 desaturateInitialColor260 = saturate( posterize130 ).rgb;
                float desaturateDot260 = dot( desaturateInitialColor260, float3( 0.299, 0.587, 0.114 ));
                float3 desaturateVar260 = lerp( desaturateInitialColor260, desaturateDot260.xxx, 0.15 );
                float temp_output_4_0_g1 = 3.0;
                float temp_output_5_0_g1 = 3.0;
                float2 appendResult7_g1 = (float2(temp_output_4_0_g1 , temp_output_5_0_g1));
                float totalFrames39_g1 = ( temp_output_4_0_g1 * temp_output_5_0_g1 );
                float2 appendResult8_g1 = (float2(totalFrames39_g1 , temp_output_5_0_g1));
                float clampResult42_g1 = clamp( 0.0 , 0.0001 , ( totalFrames39_g1 - 1.0 ) );
                float temp_output_35_0_g1 = frac( ( ( ( Time277 * 8.0 ) + clampResult42_g1 ) / totalFrames39_g1 ) );
                float2 appendResult29_g1 = (float2(temp_output_35_0_g1 , ( 1.0 - temp_output_35_0_g1 )));
                float2 temp_output_15_0_g1 = ( ( ( baseTexCoord140 * float2( 9,16 ) ) / appendResult7_g1 ) + ( floor( ( appendResult8_g1 * appendResult29_g1 ) ) / appendResult7_g1 ) );
                float4 blendOpSrc271 = float4( ( desaturateVar260 * 0.45 ) , 0.0 );
                float4 blendOpDest271 = tex2D( _TextureSample0, temp_output_15_0_g1 );
                float time172 = ( 1.5 * Time277 );
                float2 voronoiSmoothId172 = 0;
                float voronoiSmooth172 = 0.0;
                float2 coords172 = baseTexCoord140 * 15.0;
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
                float temp_output_167_0 = ( ( ( ( _CreepAmount - 1.2 ) * 0.5 ) - ( 1.0 - length( ( ( baseTexCoord140 - float2( 0.5,0.5 ) ) * float2( 2,2 ) ) ) ) ) - ( voroi172 * 0.85 ) );
                float smoothstepResult235 = smoothstep( 0.0 , 0.25 , temp_output_167_0);
                float darkInnerEdges236 = smoothstepResult235;
                float4 break126 = ( ( saturate( (( blendOpDest271 > 0.5 ) ? ( 1.0 - 2.0 * ( 1.0 - blendOpDest271 ) * ( 1.0 - blendOpSrc271 ) ) : ( 2.0 * blendOpDest271 * blendOpSrc271 ) ) )) * darkInnerEdges236 );
                float smoothstepResult171 = smoothstep( -0.05 , 0.1 , temp_output_167_0);
                float finalAlpha168 = smoothstepResult171;
                float4 appendResult127 = (float4(break126.r , break126.g , break126.b , finalAlpha168));
                float4 despairColors137 = appendResult127;
                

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
Node;AmplifyShaderEditor.CommentaryNode;143;-1209.731,-1494.117;Inherit;False;1711.659;1236.491;horribleColors;29;98;111;119;221;118;109;125;99;100;97;160;161;162;130;120;123;122;124;101;260;261;262;268;269;270;273;272;279;280;;1,1,1,1;0;0
Node;AmplifyShaderEditor.CommentaryNode;142;-2297.304,-1050.346;Inherit;False;675.1559;363.1061;texCoord;3;113;232;140;;1,1,1,1;0;0
Node;AmplifyShaderEditor.VoronoiNode;101;-478.476,-982.8018;Inherit;False;0;0;1;0;4;False;1;False;True;False;4;0;FLOAT2;0,0;False;1;FLOAT;80;False;2;FLOAT;1;False;3;FLOAT;0;False;3;FLOAT;0;FLOAT2;1;FLOAT2;2
Node;AmplifyShaderEditor.SaturateNode;124;-55.57429,-944.7128;Inherit;False;1;0;COLOR;0,0,0,0;False;1;COLOR;0
Node;AmplifyShaderEditor.SimpleMultiplyOpNode;122;-119.9547,-837.5409;Inherit;False;2;2;0;COLOR;0,0,0,0;False;1;FLOAT;0;False;1;COLOR;0
Node;AmplifyShaderEditor.SimpleSubtractOpNode;120;29.76755,-1109.249;Inherit;False;2;0;COLOR;0,0,0,0;False;1;FLOAT3;0,0,0;False;1;COLOR;0
Node;AmplifyShaderEditor.RangedFloatNode;161;-141.2505,-1000.884;Inherit;False;Constant;_Float3;Float 3;1;0;Create;True;0;0;0;False;0;False;3;0;0;0;0;1;FLOAT;0
Node;AmplifyShaderEditor.SimpleMultiplyOpNode;160;57.74955,-1190.884;Inherit;False;2;2;0;COLOR;0,0,0,0;False;1;FLOAT;0;False;1;COLOR;0
Node;AmplifyShaderEditor.DynamicAppendNode;97;-120.0675,-1212.132;Inherit;False;COLOR;4;0;FLOAT;0;False;1;FLOAT;0;False;2;FLOAT;0;False;3;FLOAT;1;False;1;COLOR;0
Node;AmplifyShaderEditor.VoronoiNode;100;-489.1362,-1120.128;Inherit;False;0;0;1;0;8;False;1;False;True;False;4;0;FLOAT2;0,0;False;1;FLOAT;0;False;2;FLOAT;1;False;3;FLOAT;0;False;3;FLOAT;0;FLOAT2;1;FLOAT2;2
Node;AmplifyShaderEditor.VoronoiNode;99;-489.457,-1280.125;Inherit;False;0;0;1;0;8;False;1;False;True;False;4;0;FLOAT2;0,0;False;1;FLOAT;0;False;2;FLOAT;1;False;3;FLOAT;0;False;3;FLOAT;0;FLOAT2;1;FLOAT2;2
Node;AmplifyShaderEditor.CommentaryNode;204;-3501.931,-2947.438;Inherit;False;1155.334;944.0067;View-Aligned;0;;1,1,1,1;0;0
Node;AmplifyShaderEditor.SimpleAddOpNode;109;-922.7985,-951.4707;Inherit;False;2;2;0;FLOAT2;0,0;False;1;FLOAT2;0.67,0.19;False;1;FLOAT2;0
Node;AmplifyShaderEditor.SimpleMultiplyOpNode;118;-761.2667,-930.6998;Inherit;False;2;2;0;FLOAT2;0,0;False;1;FLOAT2;1.13,1.13;False;1;FLOAT2;0
Node;AmplifyShaderEditor.GetLocalVarNode;221;-1195.281,-1256.939;Inherit;False;140;baseTexCoord;1;0;OBJECT;;False;1;FLOAT2;0
Node;AmplifyShaderEditor.SimpleMultiplyOpNode;119;-724.1777,-1261.527;Inherit;False;2;2;0;FLOAT2;0,0;False;1;FLOAT2;1,1;False;1;FLOAT2;0
Node;AmplifyShaderEditor.SimpleAddOpNode;111;-897.3696,-1326.413;Inherit;False;2;2;0;FLOAT2;0,0;False;1;FLOAT2;0.12,0.34;False;1;FLOAT2;0
Node;AmplifyShaderEditor.RangedFloatNode;98;-1046.99,-1070.559;Inherit;False;Constant;_Float0;Float 0;0;0;Create;True;0;0;0;False;0;False;15;12;0;100;0;1;FLOAT;0
Node;AmplifyShaderEditor.SimpleSubtractOpNode;230;-245.4178,-2784.593;Inherit;False;2;0;FLOAT;0;False;1;FLOAT;0;False;1;FLOAT;0
Node;AmplifyShaderEditor.ScreenPosInputsNode;113;-2284.689,-981.6753;Float;False;0;False;0;5;FLOAT4;0;FLOAT;1;FLOAT;2;FLOAT;3;FLOAT;4
Node;AmplifyShaderEditor.GetLocalVarNode;222;-1621.082,-2745.526;Inherit;False;140;baseTexCoord;1;0;OBJECT;;False;1;FLOAT2;0
Node;AmplifyShaderEditor.RegisterLocalVarNode;140;-1826.865,-999.017;Inherit;False;baseTexCoord;-1;True;1;0;FLOAT2;0,0;False;1;FLOAT2;0
Node;AmplifyShaderEditor.ComponentMaskNode;232;-2061.248,-933.0345;Inherit;False;True;True;False;False;1;0;FLOAT4;0,0,0,0;False;1;FLOAT2;0
Node;AmplifyShaderEditor.RegisterLocalVarNode;236;319.2753,-2174.437;Inherit;False;darkInnerEdges;-1;True;1;0;FLOAT;0;False;1;FLOAT;0
Node;AmplifyShaderEditor.RegisterLocalVarNode;168;381.2388,-2394.036;Inherit;False;finalAlpha;-1;True;1;0;FLOAT;0;False;1;FLOAT;0
Node;AmplifyShaderEditor.SmoothstepOpNode;171;-86.38098,-2511.716;Inherit;False;3;0;FLOAT;0;False;1;FLOAT;-0.05;False;2;FLOAT;0.1;False;1;FLOAT;0
Node;AmplifyShaderEditor.RegisterLocalVarNode;137;1016.772,-516.6773;Inherit;False;despairColors;-1;True;1;0;COLOR;0,0,0,0;False;1;COLOR;0
Node;AmplifyShaderEditor.PosterizeNode;130;-258.4145,-688.0973;Inherit;False;3;2;1;COLOR;0,0,0,0;False;0;INT;3;False;1;COLOR;0
Node;AmplifyShaderEditor.SaturateNode;125;-41.41827,-724.077;Inherit;False;1;0;COLOR;0,0,0,0;False;1;COLOR;0
Node;AmplifyShaderEditor.RangedFloatNode;262;68.58636,-647.8509;Inherit;False;Constant;_Float1;Float 1;1;0;Create;True;0;0;0;False;0;False;0.45;0;0;0;0;1;FLOAT;0
Node;AmplifyShaderEditor.SimpleMultiplyOpNode;261;343.5864,-738.8509;Inherit;False;2;2;0;FLOAT3;0,0,0;False;1;FLOAT;0;False;1;FLOAT3;0
Node;AmplifyShaderEditor.SmoothstepOpNode;235;-87.72147,-2357.687;Inherit;False;3;0;FLOAT;0;False;1;FLOAT;0;False;2;FLOAT;0.25;False;1;FLOAT;0
Node;AmplifyShaderEditor.GetLocalVarNode;150;590.7191,-2232.205;Inherit;False;137;despairColors;1;0;OBJECT;;False;1;COLOR;0
Node;AmplifyShaderEditor.TemplateMultiPassMasterNode;1;818.6342,-2351.213;Float;False;True;-1;2;ASEMaterialInspector;0;3;AlonWoof/Amy/DespairOverlay;5056123faa0c79b47ab6ad7e8bf059a4;True;Default;0;0;Default;2;False;True;3;1;False;;10;False;;0;1;False;;0;False;;False;False;False;False;False;False;False;False;False;False;False;False;True;2;False;;False;True;True;True;True;True;0;True;_ColorMask;False;False;False;False;False;False;False;True;True;0;True;_Stencil;255;True;_StencilReadMask;255;True;_StencilWriteMask;0;True;_StencilComp;0;True;_StencilOp;0;False;;0;False;;0;False;;0;False;;0;False;;0;False;;False;True;2;False;;True;0;True;unity_GUIZTestMode;False;True;5;Queue=Transparent=Queue=0;IgnoreProjector=True;RenderType=Transparent=RenderType;PreviewType=Plane;CanUseSpriteAtlas=True;False;False;0;False;False;False;False;False;False;False;False;False;False;False;False;False;False;False;False;False;False;False;False;False;False;False;False;False;False;False;False;False;False;True;2;False;0;;0;0;Standard;0;0;1;True;False;;False;0
Node;AmplifyShaderEditor.SimpleSubtractOpNode;263;-1496.042,-3045.365;Inherit;False;2;0;FLOAT2;0,0;False;1;FLOAT2;0.5,0.5;False;1;FLOAT2;0
Node;AmplifyShaderEditor.SimpleMultiplyOpNode;264;-1353.042,-3089.365;Inherit;False;2;2;0;FLOAT2;0,0;False;1;FLOAT2;2,2;False;1;FLOAT2;0
Node;AmplifyShaderEditor.LengthOpNode;265;-1188.042,-3065.365;Inherit;False;1;0;FLOAT2;0,0;False;1;FLOAT;0
Node;AmplifyShaderEditor.OneMinusNode;266;-1010.042,-3019.365;Inherit;False;1;0;FLOAT;0;False;1;FLOAT;0
Node;AmplifyShaderEditor.DesaturateOpNode;260;117.5864,-753.8509;Inherit;False;2;0;FLOAT3;0,0,0;False;1;FLOAT;0.15;False;1;FLOAT3;0
Node;AmplifyShaderEditor.Vector3Node;162;-515.5865,-870.3358;Inherit;False;Constant;_Vector0;Vector 0;1;0;Create;True;0;0;0;False;0;False;0.35,0.45,0.65;0,0,0;0;4;FLOAT3;0;FLOAT;1;FLOAT;2;FLOAT;3
Node;AmplifyShaderEditor.RangedFloatNode;123;-496.4098,-726.1779;Inherit;False;Constant;_Float2;Float 1;1;0;Create;True;0;0;0;False;0;False;6;0;0;0;0;1;FLOAT;0
Node;AmplifyShaderEditor.VoronoiNode;172;-1017.677,-2579.534;Inherit;False;0;0;1;0;4;False;1;False;True;False;4;0;FLOAT2;0,0;False;1;FLOAT;0;False;2;FLOAT;15;False;3;FLOAT;0;False;3;FLOAT;0;FLOAT2;1;FLOAT2;2
Node;AmplifyShaderEditor.SimpleMultiplyOpNode;183;-651.4814,-2485.883;Inherit;False;2;2;0;FLOAT;0;False;1;FLOAT;0.85;False;1;FLOAT;0
Node;AmplifyShaderEditor.RangedFloatNode;228;-1108.303,-2716.813;Inherit;False;Property;_CreepAmount;CreepAmount;0;0;Create;True;0;0;0;False;0;False;1;0;0;1;0;1;FLOAT;0
Node;AmplifyShaderEditor.DynamicAppendNode;127;944.9188,-635.8115;Inherit;False;COLOR;4;0;FLOAT;0;False;1;FLOAT;0;False;2;FLOAT;0;False;3;FLOAT;1;False;1;COLOR;0
Node;AmplifyShaderEditor.GetLocalVarNode;169;753.2694,-494.7999;Inherit;False;168;finalAlpha;1;0;OBJECT;;False;1;FLOAT;0
Node;AmplifyShaderEditor.BreakToComponentsNode;126;823.05,-661.0276;Inherit;False;COLOR;1;0;COLOR;0,0,0,0;False;16;FLOAT;0;FLOAT;1;FLOAT;2;FLOAT;3;FLOAT;4;FLOAT;5;FLOAT;6;FLOAT;7;FLOAT;8;FLOAT;9;FLOAT;10;FLOAT;11;FLOAT;12;FLOAT;13;FLOAT;14;FLOAT;15
Node;AmplifyShaderEditor.SimpleMultiplyOpNode;237;681.4049,-687.2158;Inherit;False;2;2;0;COLOR;0,0,0,0;False;1;FLOAT;0;False;1;COLOR;0
Node;AmplifyShaderEditor.SimpleSubtractOpNode;267;-792.5256,-2702.979;Inherit;False;2;0;FLOAT;0;False;1;FLOAT;1.2;False;1;FLOAT;0
Node;AmplifyShaderEditor.SimpleSubtractOpNode;167;-429.489,-2473.006;Inherit;False;2;0;FLOAT;0;False;1;FLOAT;0;False;1;FLOAT;0
Node;AmplifyShaderEditor.SimpleMultiplyOpNode;229;-590.3419,-2708.36;Inherit;False;2;2;0;FLOAT;0;False;1;FLOAT;0.5;False;1;FLOAT;0
Node;AmplifyShaderEditor.GetLocalVarNode;238;529.1889,-424.7218;Inherit;False;236;darkInnerEdges;1;0;OBJECT;;False;1;FLOAT;0
Node;AmplifyShaderEditor.BlendOpsNode;271;333.12,-525.5573;Inherit;False;Overlay;True;3;0;FLOAT3;0,0,0;False;1;COLOR;0,0,0,0;False;2;FLOAT;1;False;1;COLOR;0
Node;AmplifyShaderEditor.SamplerNode;268;3.414246,-466.0634;Inherit;True;Property;_TextureSample0;Texture Sample 0;1;0;Create;True;0;0;0;False;0;False;-1;None;18dbff4e0c4bfb24e9eb58323fe6b52b;True;0;False;gray;Auto;False;Object;-1;Auto;Texture2D;8;0;SAMPLER2D;;False;1;FLOAT2;0,0;False;2;FLOAT;0;False;3;FLOAT2;0,0;False;4;FLOAT2;0,0;False;5;FLOAT;1;False;6;FLOAT;0;False;7;SAMPLERSTATE;;False;5;COLOR;0;FLOAT;1;FLOAT;2;FLOAT;3;FLOAT;4
Node;AmplifyShaderEditor.GetLocalVarNode;269;-636.1759,-547.5284;Inherit;False;140;baseTexCoord;1;0;OBJECT;;False;1;FLOAT2;0
Node;AmplifyShaderEditor.FunctionNode;272;-247.9323,-464.0909;Inherit;False;Flipbook;-1;;1;53c2488c220f6564ca6c90721ee16673;2,71,0,68,0;8;51;SAMPLER2D;0.0;False;13;FLOAT2;0,0;False;4;FLOAT;3;False;5;FLOAT;3;False;24;FLOAT;0;False;2;FLOAT;0;False;55;FLOAT;0;False;70;FLOAT;0;False;5;COLOR;53;FLOAT2;0;FLOAT;47;FLOAT;48;FLOAT;62
Node;AmplifyShaderEditor.SimpleMultiplyOpNode;270;-414.8258,-542.5545;Inherit;False;2;2;0;FLOAT2;0,0;False;1;FLOAT2;9,16;False;1;FLOAT2;0
Node;AmplifyShaderEditor.SimpleTimeNode;273;-589.7444,-347.4186;Inherit;False;1;0;FLOAT;8;False;1;FLOAT;0
Node;AmplifyShaderEditor.SimpleMultiplyOpNode;278;-449.616,-189.6552;Inherit;False;2;2;0;FLOAT;0;False;1;FLOAT;8;False;1;FLOAT;0
Node;AmplifyShaderEditor.GetLocalVarNode;274;-638.616,-257.6553;Inherit;False;277;Time;1;0;OBJECT;;False;1;FLOAT;0
Node;AmplifyShaderEditor.SimpleMultiplyOpNode;280;-793.616,-657.6552;Inherit;False;2;2;0;FLOAT;0;False;1;FLOAT;2;False;1;FLOAT;0
Node;AmplifyShaderEditor.GetLocalVarNode;279;-963.616,-734.6552;Inherit;False;277;Time;1;0;OBJECT;;False;1;FLOAT;0
Node;AmplifyShaderEditor.GetLocalVarNode;281;-1411.211,-2371.828;Inherit;False;277;Time;1;0;OBJECT;;False;1;FLOAT;0
Node;AmplifyShaderEditor.SimpleMultiplyOpNode;282;-1178.211,-2443.828;Inherit;False;2;2;0;FLOAT;1.5;False;1;FLOAT;0;False;1;FLOAT;0
Node;AmplifyShaderEditor.RegisterLocalVarNode;277;-737.616,-102.6552;Inherit;False;Time;-1;True;1;0;FLOAT;0;False;1;FLOAT;0
Node;AmplifyShaderEditor.RangedFloatNode;276;-916.616,-99.65515;Inherit;False;Global;_UnscaledTime;_UnscaledTime;2;0;Create;True;0;0;0;False;0;False;0;57.41143;0;0;0;1;FLOAT;0
WireConnection;101;0;118;0
WireConnection;101;1;280;0
WireConnection;101;2;98;0
WireConnection;124;0;120;0
WireConnection;122;0;124;0
WireConnection;122;1;123;0
WireConnection;120;0;160;0
WireConnection;120;1;162;0
WireConnection;160;0;97;0
WireConnection;160;1;161;0
WireConnection;97;0;99;0
WireConnection;97;1;100;0
WireConnection;97;2;101;0
WireConnection;100;0;221;0
WireConnection;100;1;280;0
WireConnection;100;2;98;0
WireConnection;99;0;119;0
WireConnection;99;1;280;0
WireConnection;99;2;98;0
WireConnection;109;0;221;0
WireConnection;118;0;109;0
WireConnection;119;0;111;0
WireConnection;111;0;221;0
WireConnection;230;0;229;0
WireConnection;230;1;266;0
WireConnection;140;0;232;0
WireConnection;232;0;113;0
WireConnection;236;0;235;0
WireConnection;168;0;171;0
WireConnection;171;0;167;0
WireConnection;137;0;127;0
WireConnection;130;1;122;0
WireConnection;125;0;130;0
WireConnection;261;0;260;0
WireConnection;261;1;262;0
WireConnection;235;0;167;0
WireConnection;1;0;150;0
WireConnection;263;0;222;0
WireConnection;264;0;263;0
WireConnection;265;0;264;0
WireConnection;266;0;265;0
WireConnection;260;0;125;0
WireConnection;172;0;222;0
WireConnection;172;1;282;0
WireConnection;183;0;172;0
WireConnection;127;0;126;0
WireConnection;127;1;126;1
WireConnection;127;2;126;2
WireConnection;127;3;169;0
WireConnection;126;0;237;0
WireConnection;237;0;271;0
WireConnection;237;1;238;0
WireConnection;267;0;228;0
WireConnection;167;0;230;0
WireConnection;167;1;183;0
WireConnection;229;0;267;0
WireConnection;271;0;261;0
WireConnection;271;1;268;0
WireConnection;268;1;272;0
WireConnection;272;13;270;0
WireConnection;272;2;278;0
WireConnection;270;0;269;0
WireConnection;278;0;274;0
WireConnection;280;0;279;0
WireConnection;282;1;281;0
WireConnection;277;0;276;0
ASEEND*/
//CHKSM=92D03BFDF5C154347BB017A87B6B4AF4716F9C45