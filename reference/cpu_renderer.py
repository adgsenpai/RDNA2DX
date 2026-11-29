"""Independent NumPy scene model, using analytic geometry and array ray batches."""
import math

import numpy as np


def parameters(time):
    tilt = .86 + .36 * math.sin(.7 * time)
    lighting = np.array([-.6 * math.cos(.8 * time), .8, -.5 + .3 * math.sin(.8 * time)], np.float32)
    return math.cos(tilt), math.sin(tilt), lighting / np.linalg.norm(lighting)


def constants(width, height, max_steps, flags=3, time=0):
    c, s, light = parameters(time)
    floats = np.array([time, c, s, *light, 5, 3, 0, 0, 0, 0], np.float32)
    return [width, height, max_steps, flags, *map(int, floats.view(np.uint32))]


def dot(a, b):
    return np.sum(a*b, axis=-1)


def normalized(a):
    return a / np.sqrt(np.maximum(dot(a, a), 1e-12))[..., None]


def sky(ray):
    return np.array([.012, .019, .032]) + np.clip(1-ray[..., 1], 0, 1)[..., None] * [.035, .049, .069]


def ground(point, shade):
    x, z = np.floor(point[..., [0, 2]]).astype(np.int64).transpose(2, 0, 1)
    tone = np.where((x ^ z) & 1, .34, .09)
    return (tone * shade)[..., None] * [.86, .93, 1]


def floor_distance(origin, ray):
    return np.clip((origin[..., 1]+1.35) / np.maximum(.0001, -ray[..., 1]), 0, 14)


def blend_floor(environment, floor, distance):
    fade = np.clip((14-distance)/6, 0, 1)[..., None]
    return environment + fade*(floor-environment)


def render(demo, width, height, max_steps, flags=3, time=0):
    y, x = np.indices((height, width))
    alpha = np.full((height, width), 255, np.uint8)
    if demo == "gradient":
        return np.stack((x, y, x ^ y, alpha), axis=-1).astype(np.uint8)
    if demo not in ("torus", "sphere"):
        raise ValueError(f"unknown scene {demo}")
    cos_tilt, sin_tilt, light = parameters(time)
    axis = np.array([-.422618262*cos_tilt, .906307787*cos_tilt, -sin_tilt])
    origin = np.array([0, 1, -4])

    def sdf(p):
        if demo == "sphere":
            return np.sqrt(dot(p, p))-1
        axial = dot(p, axis)
        radial = np.sqrt(np.maximum(dot(p, p)-axial**2, 0))
        return np.hypot(radial-1, axial)-.35

    u = (2*x+1-width)*.47/height
    v = -(2*y+1-height)*.47/height
    ray = normalized(np.stack((u, v-.2, 1+.2*v), axis=-1))
    far = floor_distance(origin, ray)
    t = np.zeros_like(far)
    for _ in range(max_steps):
        d = sdf(origin + t[..., None]*ray)
        active = (d > .001) & (t < far)
        if not active.any():
            break
        t = np.where(active, np.minimum(far, t+d), t)
    hit = (t < far) & (sdf(origin+t[..., None]*ray) <= .001)
    p = origin + np.where(hit, t, far)[..., None]*ray
    d = sdf(p)
    offset = .004*np.eye(3)
    normal = normalized(np.stack([sdf(p+o)-d for o in offset], axis=-1))
    normal = np.where(hit[..., None], normal, [0, 1, 0])
    visibility = np.ones_like(t)
    if flags & 2:
        shadow_origin = p+.014*normal
        distance = np.full_like(t, .035)
        active = np.ones_like(hit)
        for _ in range(20):
            d = sdf(shadow_origin+distance[..., None]*light)
            visibility = np.where(active, np.minimum(visibility, np.maximum(0, 10*d/distance)), visibility)
            active &= (d > 0) & (distance < 8)
            distance = np.where(active, np.minimum(8, distance+d), distance)
    reflected_ray = ray-2*dot(ray, normal)[..., None]*normal
    if flags & 1:
        rx, ry, _ = np.moveaxis(reflected_ray, -1, 0)
        cool = np.maximum(0, 1-np.abs(ry-.46)*6)*np.maximum(0, rx+.40)
        warm = np.maximum(0, 1-np.abs(ry-.15)*8)*np.maximum(0, -rx+.18)
        env = sky(reflected_ray)+cool[..., None]*[.78,.88,1]+warm[..., None]*[1,.65,.34]
        reflected_far = floor_distance(p, reflected_ray)
        reflected_floor = ground(p+reflected_far[..., None]*reflected_ray, .25+.75*light[1])
        reflected = blend_floor(env, reflected_floor, reflected_far)
    else:
        reflected = np.array([.035,.045,.065])
    diffuse = .012+.115*np.maximum(dot(normal, light),0)*visibility
    specular = .90*np.maximum(dot(reflected_ray, light),0)**64*visibility
    shape = (.83*reflected+diffuse[..., None])*[.88,.94,1]+specular[..., None]
    floor = ground(p, .25+.75*light[1]*visibility)
    rgb = np.where(hit[..., None], shape, blend_floor(sky(ray), floor, far))
    quantized = np.floor(255*np.sqrt(np.clip(rgb,0,1))+.5).astype(np.uint8)
    return np.dstack((quantized, alpha))
