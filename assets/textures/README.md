# Surface texture pipeline

The current environment uses shader-generated asphalt grain, terrain variation, animated water and rain-only puddle patches. These are inexpensive fallbacks and do not require large image textures.

For future imported PBR textures, use these conventions:
- `*_albedo`: sRGB base colour
- `*_normal`: tangent-space normal map
- `*_roughness`: linear roughness map
- `*_metallic`: linear metallic map
- `*_ao`: linear ambient-occlusion map

Prefer 512–1024 px for repeated city surfaces and 1024–2048 px for hero assets. Use seamless tiling and avoid uncompressed 4K maps on mobile.
