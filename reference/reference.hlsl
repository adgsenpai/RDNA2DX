// Independent source-level baseline. Only benchmark and validation paths load this shader.
cbuffer Params : register(b0) { uint4 words[4]; }
RWTexture2D<float4> framebuffer : register(u0);
RWByteAddressBuffer diagnostic : register(u1);

float distanceToShape(float3 p, float3 axis) {
#if defined(SPHERE)
    return length(p) - 1.0;
#else
    float axial = dot(p, axis);
    float radial = sqrt(max(dot(p,p) - axial*axial, 0.0));
    return length(float2(radial - 1.0, axial)) - 0.35;
#endif
}

float3 normalAt(float3 p, float3 axis) {
    float d = distanceToShape(p, axis);
    float3 n = float3(distanceToShape(p+float3(.004,0,0), axis),
                      distanceToShape(p+float3(0,.004,0), axis),
                      distanceToShape(p+float3(0,0,.004), axis)) - d;
    return n * rsqrt(max(dot(n,n), 1e-12));
}

float visibility(float3 p, float3 n, float3 axis, float3 light) {
    float t = .035, vis = 1;
    float3 origin = p + .014*n;
    [loop] for (uint j=0; j<20; j++) {
        float d = distanceToShape(origin + t*light, axis);
        vis = min(vis, max(0.0, 10*d/t));
        if (d <= 0 || t >= 8) break;
        t = min(8.0, t+d);
    }
    return vis;
}

float3 sky(float3 dir) {
    return float3(.012,.019,.032) + float3(.035,.049,.069)*saturate(1-dir.y);
}

float3 floorColor(float2 xz, float shade) {
    int2 tile = (int2)floor(xz);
    float tone = ((tile.x ^ tile.y) & 1) ? .34 : .09;
    return tone * shade * float3(.86,.93,1);
}

float floorDistance(float3 origin, float3 dir) {
    return clamp((origin.y + 1.35) / max(.0001, -dir.y), 0.0, 14.0);
}

float3 bounce(float3 origin, float3 dir, float3 light) {
    float cool = max(0.0, 1-abs(dir.y-.46)*6) * max(0.0,dir.x+.40);
    float warm = max(0.0, 1-abs(dir.y-.15)*8) * max(0.0,-dir.x+.18);
    float3 env = sky(dir) + cool*float3(.78,.88,1) + warm*float3(1,.65,.34);
    float t = floorDistance(origin, dir);
    float3 ground = floorColor(origin.xz+t*dir.xz, .25+.75*light.y);
    return lerp(env, ground, saturate((14-t)/6));
}

[numthreads(32,1,1)]
void main(uint3 id : SV_DispatchThreadID) {
    uint2 dims = words[0].xy;
    if (any(id.xy>=dims)) return;
#if defined(ARITHMETIC)
    if (any(id.xy != 0)) return;
    float total = asfloat(words[2].z) + asfloat(words[2].w);
    diagnostic.Store(0, asuint(total));
    diagnostic.Store(4, asuint(total * asfloat(words[2].w)));
#elif defined(GRADIENT)
    uint3 rgb = uint3(id.x,id.y,id.x ^ id.y) & 255u;
    framebuffer[id.xy] = float4(float3(rgb)/255.0,1);
#else
    float3 origin = float3(0,1,-4);
    float2 uv = ((2.0*id.xy+1)-float2(dims))*float2(.47,-.47)/dims.y;
    float3 ray = normalize(float3(uv.x, uv.y-.2, 1+.2*uv.y));
    float3 axis = float3(-.422618262*asfloat(words[1].y), .906307787*asfloat(words[1].y), -asfloat(words[1].z));
    float3 light = asfloat(uint3(words[1].w,words[2].xy));
    float limit = floorDistance(origin,ray), t=0;
    [loop] for (uint i=0; i<words[0].z; i++) {
        float d = distanceToShape(origin+t*ray,axis);
        if (d<=.001 || t >= limit) break;
        t = min(t+d,limit);
    }
    bool hit = t<limit && distanceToShape(origin+t*ray,axis)<=.001;
    float3 p = origin + (hit ? t : limit)*ray;
    float3 n = hit ? normalAt(p,axis) : float3(0,1,0);
    float vis = (words[0].w & 2) ? visibility(p,n,axis,light) : 1;
    float3 color;
    if (hit) {
        float3 r = reflect(ray,n);
        float3 reflected = (words[0].w & 1) ? bounce(p,r,light) : float3(.035,.045,.065);
        float direct = .012+.115*max(dot(n,light),0.0)*vis;
        float specular = .90*pow(max(dot(r,light),0.0),64.0)*vis;
        color = float3(.88,.94,1)*(.83*reflected + direct) + specular;
    } else {
        float3 ground = floorColor(p.xz, .25+.75*light.y*vis);
        color = lerp(sky(ray),ground,saturate((14-limit)/6));
    }
    framebuffer[id.xy] = float4(floor(255.0*sqrt(saturate(color))+.5)/255.0,1);
#endif
}
