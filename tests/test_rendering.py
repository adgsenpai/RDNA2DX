import numpy as np
import pytest

from compiler.interpreter import run
from reference.cpu_renderer import constants, render
from scripts.image_metrics import image_metrics


@pytest.mark.parametrize('demo', ['gradient','sphere','torus'])
def test_binary_frame_against_scene_model(sample,demo):
    blob, abi = sample(demo)
    w,h = 35,20
    data = run(blob,abi,constants(w,h,48),w,h)
    rgba = data.astype('<u4').view(np.uint8).reshape(h,w,4)
    expected = render(demo,w,h,48)
    metrics = image_metrics(rgba, expected)
    assert metrics['within_1_rgb_pct'] > 99.5
    assert np.all(rgba[...,3] == 255)


def test_visual_features():
    ref = render('torus',160,90,48)
    for flags,time in [(1,0), (2,0), (3,1.6)]:
        assert image_metrics(ref, render('torus',160,90,48,flags,time))['matching_pixels_pct'] < 98
