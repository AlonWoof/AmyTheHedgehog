using System.Collections.Generic;
using UnityEditor;
using UnityEngine;

public class PrefabSnapshotWindow : EditorWindow
{
    private GameObject targetPrefab;

    private class NodeData
    {
        public bool activeSelf;
        public Material[] sharedMaterials;
        public List<ComponentData> customComponents = new List<ComponentData>();
    }

    private class ComponentData
    {
        public System.Type type;
        public string json;
        public Dictionary<string, string> internalObjectPaths = new Dictionary<string, string>();
        public Dictionary<string, Object> externalObjects = new Dictionary<string, Object>();
    }

    private Dictionary<string, NodeData> snapshot = new Dictionary<string, NodeData>();

    [MenuItem("Tools/Prefab Snapshot & Restore")]
    public static void ShowWindow()
    {
        GetWindow<PrefabSnapshotWindow>("Prefab Snapshot");
    }

    private void OnGUI()
    {
        GUILayout.Label("Unity 2020.3 Prefab Override Saver", EditorStyles.boldLabel);
        targetPrefab = (GameObject)EditorGUILayout.ObjectField("Target Prefab", targetPrefab, typeof(GameObject), false);

        GUI.enabled = targetPrefab != null;
        if (GUILayout.Button("1. Take Snapshot (Before FBX Edit)"))
        {
            TakeSnapshot();
        }

        GUI.enabled = targetPrefab != null && snapshot.Count > 0;
        if (GUILayout.Button("2. Restore Snapshot (After FBX Reimport)"))
        {
            RestoreSnapshot();
        }
        GUI.enabled = true;

        if (snapshot.Count > 0)
        {
            EditorGUILayout.HelpBox($"Snapshot stored in memory ({snapshot.Count} nodes recorded).", MessageType.Info);
        }
    }

    private void TakeSnapshot()
    {
        snapshot.Clear();
        string assetPath = AssetDatabase.GetAssetPath(targetPrefab);
        GameObject root = PrefabUtility.LoadPrefabContents(assetPath);

        try
        {
            foreach (Transform t in root.GetComponentsInChildren<Transform>(true))
            {
                string path = GetRelativePath(root.transform, t);
                var data = new NodeData { activeSelf = t.gameObject.activeSelf };

                var renderer = t.GetComponent<Renderer>();
                if (renderer != null)
                {
                    data.sharedMaterials = renderer.sharedMaterials;
                }

                // Capture custom scripts (MonoBehaviours) and their serialized references
                foreach (var mb in t.GetComponents<MonoBehaviour>())
                {
                    if (mb == null) continue;
                    var compData = new ComponentData
                    {
                        type = mb.GetType(),
                        json = EditorJsonUtility.ToJson(mb)
                    };

                    SerializedObject so = new SerializedObject(mb);
                    SerializedProperty prop = so.GetIterator();
                    while (prop.NextVisible(true))
                    {
                        if (prop.propertyType == SerializedPropertyType.ObjectReference && prop.objectReferenceValue != null)
                        {
                            Transform refTransform = GetTransformFromObject(prop.objectReferenceValue);
                            if (refTransform != null && refTransform.IsChildOf(root.transform))
                            {
                                // Store internal Prefab reference by relative hierarchy path
                                string targetPath = GetRelativePath(root.transform, refTransform);
                                string compType = prop.objectReferenceValue is Component ? prop.objectReferenceValue.GetType().AssemblyQualifiedName : "GameObject";
                                compData.internalObjectPaths[prop.propertyPath] = $"{targetPath}|{compType}";
                            }
                            else
                            {
                                // Store external asset reference (AudioClips, ScriptableObjects, etc.)
                                compData.externalObjects[prop.propertyPath] = prop.objectReferenceValue;
                            }
                        }
                    }
                    data.customComponents.Add(compData);
                }

                snapshot[path] = data;
            }
            Debug.Log($"[PrefabSnapshot] Captured {snapshot.Count} nodes from '{targetPrefab.name}'.");
        }
        finally
        {
            PrefabUtility.UnloadPrefabContents(root);
        }
    }

    private void RestoreSnapshot()
    {
        string assetPath = AssetDatabase.GetAssetPath(targetPrefab);
        GameObject root = PrefabUtility.LoadPrefabContents(assetPath);

        try
        {
            var pathLookup = new Dictionary<string, Transform>();
            foreach (Transform t in root.GetComponentsInChildren<Transform>(true))
            {
                pathLookup[GetRelativePath(root.transform, t)] = t;
            }

            foreach (var kvp in snapshot)
            {
                if (!pathLookup.TryGetValue(kvp.Key, out Transform t)) continue;
                NodeData data = kvp.Value;

                t.gameObject.SetActive(data.activeSelf);

                var renderer = t.GetComponent<Renderer>();
                if (renderer != null && data.sharedMaterials != null)
                {
                    renderer.sharedMaterials = data.sharedMaterials;
                }

                foreach (var compData in data.customComponents)
                {
                    Component comp = t.GetComponent(compData.type);
                    if (comp == null) comp = t.gameObject.AddComponent(compData.type);

                    EditorJsonUtility.FromJsonOverwrite(compData.json, comp);

                    SerializedObject so = new SerializedObject(comp);
                    foreach (var ext in compData.externalObjects)
                    {
                        var prop = so.FindProperty(ext.Key);
                        if (prop != null) prop.objectReferenceValue = ext.Value;
                    }

                    foreach (var internalRef in compData.internalObjectPaths)
                    {
                        var prop = so.FindProperty(internalRef.Key);
                        if (prop == null) continue;

                        string[] split = internalRef.Value.Split('|');
                        if (pathLookup.TryGetValue(split[0], out Transform targetT))
                        {
                            if (split[1] == "GameObject")
                            {
                                prop.objectReferenceValue = targetT.gameObject;
                            }
                            else
                            {
                                var targetType = System.Type.GetType(split[1]);
                                if (targetType != null)
                                    prop.objectReferenceValue = targetT.GetComponent(targetType);
                            }
                        }
                    }
                    so.ApplyModifiedPropertiesWithoutUndo();
                }
            }

            PrefabUtility.SaveAsPrefabAsset(root, assetPath);
            Debug.Log($"[PrefabSnapshot] Restored snapshot onto '{targetPrefab.name}'!");
        }
        finally
        {
            PrefabUtility.UnloadPrefabContents(root);
        }
    }

    private static string GetRelativePath(Transform root, Transform target)
    {
        if (target == root) return "";
        string path = target.name;
        while (target.parent != null && target.parent != root)
        {
            target = target.parent;
            path = target.name + "/" + path;
        }
        return path;
    }

    private static Transform GetTransformFromObject(Object obj)
    {
        if (obj is GameObject go) return go.transform;
        if (obj is Component c) return c.transform;
        return null;
    }
}
