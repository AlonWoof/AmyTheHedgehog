// Made with Amplify Shader Editor v1.9.1.5
// Available at the Unity Asset Store - http://u3d.as/y3X 
Shader "AlonWoof/Amy/ComfortBarShader"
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

        _sparkleTex("sparkleTex", 2D) = "white" {}
        _SparkleScale("SparkleScale", Range( 0 , 0.05)) = 0.01
        _Float0("Float 0", Range( 0 , 2)) = 0
        _comfortColorLight("comfortColorLight", Color) = (0.9611923,0.5707547,1,1)
        _comfortColorDark("comfortColorDark", Color) = (0.764151,0.2775454,0.5068117,1)
        _SparkleIntensity("SparkleIntensity", Float) = 1.5
        _SparkleColor("SparkleColor", Color) = (1,0.9842033,0.8443396,1)
        _scrollSpeed("scrollSpeed", Float) = 0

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

            uniform sampler2D _sparkleTex;
            uniform float _scrollSpeed;
            uniform float _SparkleScale;
            uniform float4 _SparkleColor;
            uniform float _SparkleIntensity;
            uniform float4 _comfortColorDark;
            uniform float4 _comfortColorLight;
            uniform float _Float0;

            
            v2f vert(appdata_t v )
            {
                v2f OUT;
                UNITY_SETUP_INSTANCE_ID(v);
                UNITY_INITIALIZE_VERTEX_OUTPUT_STEREO(OUT);

                float3 ase_worldPos = mul(unity_ObjectToWorld, float4( (v.vertex).xyz, 1 )).xyz;
                OUT.ase_texcoord3.xyz = ase_worldPos;
                
                
                //setting value to unused interpolator channels and avoid initialization warnings
                OUT.ase_texcoord3.w = 0;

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

                float2 temp_cast_0 = (_scrollSpeed).xx;
                float3 ase_worldPos = IN.ase_texcoord3.xyz;
                float3 texCoord63 = ase_worldPos;
                float3 temp_output_59_0 = ( texCoord63 * _SparkleScale );
                float2 panner26 = ( 1.0 * _Time.y * temp_cast_0 + ( temp_output_59_0 * float3( 1.1,1.2,0 ) ).xy);
                float2 temp_cast_2 = (( 0.0 - _scrollSpeed )).xx;
                float2 panner21 = ( 1.0 * _Time.y * temp_cast_2 + temp_output_59_0.xy);
                float4 finalSparkle65 = ( ( pow( saturate( min( tex2D( _sparkleTex, panner26 ).r , tex2D( _sparkleTex, panner21 ).g ) ) , 2.0 ) * _SparkleColor ) * _SparkleIntensity );
                float2 texCoord72 = IN.texcoord.xy * float2( 1,1 ) + float2( 0,0 );
                float4 lerpResult71 = lerp( _comfortColorDark , _comfortColorLight , saturate( pow( ( texCoord72.x * _Float0 ) , 3.0 ) ));
                float4 baseColor25 = ( lerpResult71 * IN.color );
                float4 appendResult53 = (float4(( finalSparkle65 + baseColor25 )));
                

                half4 color = appendResult53;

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
Node;AmplifyShaderEditor.CommentaryNode;68;-3032.156,-243.2084;Inherit;False;2512.673;1534.904;Sparkle;19;59;64;21;34;81;30;31;35;32;26;78;77;42;48;65;47;43;60;87;;1,1,1,1;0;0
Node;AmplifyShaderEditor.CommentaryNode;67;-3595.937,-589.8657;Inherit;False;576.4368;378.1115;UVCoords;2;63;58;;1,1,1,1;0;0
Node;AmplifyShaderEditor.CommentaryNode;61;-2890.435,-1508.814;Inherit;False;1273.791;730.4083;BarBG;12;23;62;54;25;24;70;71;72;73;74;75;76;;1,1,1,1;0;0
Node;AmplifyShaderEditor.SimpleAddOpNode;46;203.0289,-177.6511;Inherit;False;2;2;0;COLOR;0,0,0,0;False;1;COLOR;0,0,0,0;False;1;COLOR;0
Node;AmplifyShaderEditor.DynamicAppendNode;53;360.9994,-180.6089;Inherit;False;COLOR;4;0;FLOAT4;0,0,0,0;False;1;FLOAT;0;False;2;FLOAT;0;False;3;FLOAT;0;False;1;COLOR;0
Node;AmplifyShaderEditor.GetLocalVarNode;40;-55.29917,-133.8095;Inherit;False;25;baseColor;1;0;OBJECT;;False;1;COLOR;0
Node;AmplifyShaderEditor.GetLocalVarNode;66;-61.15979,-214.1423;Inherit;False;65;finalSparkle;1;0;OBJECT;;False;1;COLOR;0
Node;AmplifyShaderEditor.WorldPosInputsNode;58;-3522.21,-487.9899;Inherit;False;0;4;FLOAT3;0;FLOAT;1;FLOAT;2;FLOAT;3
Node;AmplifyShaderEditor.RegisterLocalVarNode;63;-3277.02,-467.1823;Inherit;False;texCoord;-1;True;1;0;FLOAT3;0,0,0;False;1;FLOAT3;0
Node;AmplifyShaderEditor.RegisterLocalVarNode;25;-1864.588,-1241.893;Inherit;False;baseColor;-1;True;1;0;COLOR;0,0,0,0;False;1;COLOR;0
Node;AmplifyShaderEditor.SimpleMultiplyOpNode;24;-2014.322,-1258.264;Inherit;False;2;2;0;COLOR;0,0,0,0;False;1;COLOR;0,0,0,0;False;1;COLOR;0
Node;AmplifyShaderEditor.LerpOp;71;-2235.303,-1394.1;Inherit;False;3;0;COLOR;0,0,0,0;False;1;COLOR;0,0,0,0;False;2;FLOAT;0;False;1;COLOR;0
Node;AmplifyShaderEditor.VertexColorNode;23;-2122.484,-1076.536;Inherit;False;0;5;COLOR;0;FLOAT;1;FLOAT;2;FLOAT;3;FLOAT;4
Node;AmplifyShaderEditor.RangedFloatNode;76;-2844.72,-921.9433;Inherit;False;Property;_Float0;Float 0;2;0;Create;True;0;0;0;False;0;False;0;1.2;0;2;0;1;FLOAT;0
Node;AmplifyShaderEditor.SaturateNode;74;-2284.795,-1113.433;Inherit;False;1;0;FLOAT;0;False;1;FLOAT;0
Node;AmplifyShaderEditor.TextureCoordinatesNode;72;-2857.565,-1090.882;Inherit;False;0;-1;2;3;2;SAMPLER2D;;False;0;FLOAT2;1,1;False;1;FLOAT2;0,0;False;5;FLOAT2;0;FLOAT;1;FLOAT;2;FLOAT;3;FLOAT;4
Node;AmplifyShaderEditor.BreakToComponentsNode;70;-2630.632,-1092.762;Inherit;False;FLOAT2;1;0;FLOAT2;0,0;False;16;FLOAT;0;FLOAT;1;FLOAT;2;FLOAT;3;FLOAT;4;FLOAT;5;FLOAT;6;FLOAT;7;FLOAT;8;FLOAT;9;FLOAT;10;FLOAT;11;FLOAT;12;FLOAT;13;FLOAT;14;FLOAT;15
Node;AmplifyShaderEditor.PowerNode;73;-2419.519,-1216.993;Inherit;False;False;2;0;FLOAT;0;False;1;FLOAT;3;False;1;FLOAT;0
Node;AmplifyShaderEditor.SimpleMultiplyOpNode;75;-2495.212,-1023.347;Inherit;False;2;2;0;FLOAT;0;False;1;FLOAT;0.5;False;1;FLOAT;0
Node;AmplifyShaderEditor.SimpleMultiplyOpNode;47;-1421.523,683.3264;Inherit;False;2;2;0;COLOR;0,0,0,0;False;1;FLOAT;0;False;1;COLOR;0
Node;AmplifyShaderEditor.SimpleMultiplyOpNode;43;-1350.89,492.0828;Inherit;False;2;2;0;FLOAT;0;False;1;COLOR;0,0,0,0;False;1;COLOR;0
Node;AmplifyShaderEditor.RegisterLocalVarNode;65;-1262.35,623.7638;Inherit;False;finalSparkle;-1;True;1;0;COLOR;0,0,0,0;False;1;COLOR;0
Node;AmplifyShaderEditor.ColorNode;42;-1655.163,588.4689;Inherit;False;Property;_SparkleColor;SparkleColor;6;0;Create;True;0;0;0;False;0;False;1,0.9842033,0.8443396,1;0.9809507,0.8349056,1,1;True;0;5;COLOR;0;FLOAT;1;FLOAT;2;FLOAT;3;FLOAT;4
Node;AmplifyShaderEditor.RangedFloatNode;77;-2740.498,304.1656;Inherit;False;Property;_scrollSpeed;scrollSpeed;7;0;Create;True;0;0;0;False;0;False;0;0.03;0;0;0;1;FLOAT;0
Node;AmplifyShaderEditor.SimpleSubtractOpNode;78;-2554.344,335.3999;Inherit;False;2;0;FLOAT;0;False;1;FLOAT;0;False;1;FLOAT;0
Node;AmplifyShaderEditor.PowerNode;35;-1271.508,362.9236;Inherit;False;False;2;0;FLOAT;0;False;1;FLOAT;2;False;1;FLOAT;0
Node;AmplifyShaderEditor.SamplerNode;31;-1938.462,23.98221;Inherit;True;Property;_TextureSample2;Texture Sample 1;1;0;Create;True;0;0;0;False;0;False;-1;None;None;True;0;False;white;Auto;False;Object;-1;Auto;Texture2D;8;0;SAMPLER2D;;False;1;FLOAT2;0,0;False;2;FLOAT;0;False;3;FLOAT2;0,0;False;4;FLOAT2;0,0;False;5;FLOAT;1;False;6;FLOAT;0;False;7;SAMPLERSTATE;;False;5;COLOR;0;FLOAT;1;FLOAT;2;FLOAT;3;FLOAT;4
Node;AmplifyShaderEditor.SamplerNode;30;-1941.325,337.906;Inherit;True;Property;_TextureSample1;Texture Sample 1;1;0;Create;True;0;0;0;False;0;False;-1;None;None;True;0;False;white;Auto;False;Object;-1;Auto;Texture2D;8;0;SAMPLER2D;;False;1;FLOAT2;0,0;False;2;FLOAT;0;False;3;FLOAT2;0,0;False;4;FLOAT2;0,0;False;5;FLOAT;1;False;6;FLOAT;0;False;7;SAMPLERSTATE;;False;5;COLOR;0;FLOAT;1;FLOAT;2;FLOAT;3;FLOAT;4
Node;AmplifyShaderEditor.SimpleMinOpNode;81;-1481.159,270.9199;Inherit;False;2;0;FLOAT;0;False;1;FLOAT;0;False;1;FLOAT;0
Node;AmplifyShaderEditor.SaturateNode;34;-1347.758,270.377;Inherit;False;1;0;FLOAT;0;False;1;FLOAT;0
Node;AmplifyShaderEditor.RangedFloatNode;48;-1682.343,809.4212;Inherit;False;Property;_SparkleIntensity;SparkleIntensity;5;0;Create;True;0;0;0;False;0;False;1.5;3;0;0;0;1;FLOAT;0
Node;AmplifyShaderEditor.GetLocalVarNode;64;-2765.086,-43.13528;Inherit;False;63;texCoord;1;0;OBJECT;;False;1;FLOAT3;0
Node;AmplifyShaderEditor.PannerNode;26;-2204.363,-17.9846;Inherit;False;3;0;FLOAT2;0,0;False;2;FLOAT2;-0.01,-0.01;False;1;FLOAT;1;False;1;FLOAT2;0
Node;AmplifyShaderEditor.PannerNode;21;-2171.318,182.3611;Inherit;False;3;0;FLOAT2;0,0;False;2;FLOAT2;0.01,0.01;False;1;FLOAT;1;False;1;FLOAT2;0
Node;AmplifyShaderEditor.RangedFloatNode;60;-2927.402,47.02652;Inherit;False;Property;_SparkleScale;SparkleScale;1;0;Create;True;0;0;0;False;0;False;0.01;0.0041;0;0.05;0;1;FLOAT;0
Node;AmplifyShaderEditor.SimpleMultiplyOpNode;59;-2578.18,-12.40012;Inherit;False;2;2;0;FLOAT3;0,0,0;False;1;FLOAT;0.01;False;1;FLOAT3;0
Node;AmplifyShaderEditor.SimpleMultiplyOpNode;87;-2381.194,-91.83096;Inherit;False;2;2;0;FLOAT3;0,0,0;False;1;FLOAT3;1.1,1.2,0;False;1;FLOAT3;0
Node;AmplifyShaderEditor.TexturePropertyNode;32;-2361.915,395.7598;Inherit;True;Property;_sparkleTex;sparkleTex;0;0;Create;True;0;0;0;False;0;False;None;f84d27d0c023896499a3a144f91d69bb;False;white;Auto;Texture2D;-1;0;2;SAMPLER2D;0;SAMPLERSTATE;1
Node;AmplifyShaderEditor.TemplateMultiPassMasterNode;1;566.0785,-176.3333;Float;False;True;-1;2;ASEMaterialInspector;0;3;AlonWoof/Amy/ComfortBarShader;5056123faa0c79b47ab6ad7e8bf059a4;True;Default;0;0;Default;2;False;True;3;1;False;;10;False;;0;1;False;;0;False;;False;False;False;False;False;False;False;False;False;False;False;False;True;2;False;;False;True;True;True;True;True;0;True;_ColorMask;False;False;False;False;False;False;False;True;True;0;True;_Stencil;255;True;_StencilReadMask;255;True;_StencilWriteMask;0;True;_StencilComp;0;True;_StencilOp;0;False;;0;False;;0;False;;0;False;;0;False;;0;False;;False;True;2;False;;True;0;True;unity_GUIZTestMode;False;True;5;Queue=Transparent=Queue=0;IgnoreProjector=True;RenderType=Transparent=RenderType;PreviewType=Plane;CanUseSpriteAtlas=True;False;False;0;False;False;False;False;False;False;False;False;False;False;False;False;False;False;False;False;False;False;False;False;False;False;False;False;False;False;False;False;False;False;True;2;False;0;;0;0;Standard;0;0;1;True;False;;False;0
Node;AmplifyShaderEditor.ColorNode;62;-2825.63,-1278.918;Inherit;False;Property;_comfortColorLight;comfortColorLight;3;0;Create;True;0;0;0;False;0;False;0.9611923,0.5707547,1,1;1,0.8822756,0.572549,1;True;0;5;COLOR;0;FLOAT;1;FLOAT;2;FLOAT;3;FLOAT;4
Node;AmplifyShaderEditor.ColorNode;54;-2833.532,-1446.767;Inherit;False;Property;_comfortColorDark;comfortColorDark;4;0;Create;True;0;0;0;False;0;False;0.764151,0.2775454,0.5068117,1;0.7647059,0.5031838,0.2784314,1;True;0;5;COLOR;0;FLOAT;1;FLOAT;2;FLOAT;3;FLOAT;4
WireConnection;46;0;66;0
WireConnection;46;1;40;0
WireConnection;53;0;46;0
WireConnection;63;0;58;0
WireConnection;25;0;24;0
WireConnection;24;0;71;0
WireConnection;24;1;23;0
WireConnection;71;0;54;0
WireConnection;71;1;62;0
WireConnection;71;2;74;0
WireConnection;74;0;73;0
WireConnection;70;0;72;0
WireConnection;73;0;75;0
WireConnection;75;0;70;0
WireConnection;75;1;76;0
WireConnection;47;0;43;0
WireConnection;47;1;48;0
WireConnection;43;0;35;0
WireConnection;43;1;42;0
WireConnection;65;0;47;0
WireConnection;78;1;77;0
WireConnection;35;0;34;0
WireConnection;31;0;32;0
WireConnection;31;1;26;0
WireConnection;30;0;32;0
WireConnection;30;1;21;0
WireConnection;81;0;31;1
WireConnection;81;1;30;2
WireConnection;34;0;81;0
WireConnection;26;0;87;0
WireConnection;26;2;77;0
WireConnection;21;0;59;0
WireConnection;21;2;78;0
WireConnection;59;0;64;0
WireConnection;59;1;60;0
WireConnection;87;0;59;0
WireConnection;1;0;53;0
ASEEND*/
//CHKSM=FD06EEE7498C010CA1D9B8A00024C240F06C6E65