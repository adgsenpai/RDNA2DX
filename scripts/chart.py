"""Generate publication charts with PGFPlots and export a portable PNG preview."""
from pathlib import Path
import shutil
import subprocess


def chart(name, ylabel, categories, series, precision):
    work = Path("build/charts")
    work.mkdir(parents=True, exist_ok=True)
    lines = [r"\documentclass[border=5pt]{standalone}", r"\usepackage{pgfplots}",
             r"\pgfplotsset{compat=1.18}", r"\definecolor{blue}{HTML}{275981}",
             r"\definecolor{gold}{HTML}{B4582B}", r"\begin{document}\begin{tikzpicture}",
             r"\begin{axis}[width=13cm,height=6cm,ybar,ymin=0,bar width=12pt,"
             r"ylabel={" + ylabel + r"},symbolic x coords={" + ",".join(categories) + "},"
             r"xtick=data,enlarge x limits=0.3,enlarge y limits={upper,value=0.23},"
             r"ymajorgrids=true,grid style={gray!20},axis lines*=left,tick style={draw=none},"
             r"legend style={at={(0.5,1.04)},anchor=south,legend columns=2,draw=none,column sep=1em},"
             r"nodes near coords,nodes near coords style={font=\scriptsize},"
             r"/pgf/number format/fixed,/pgf/number format/precision=" + str(precision) + "]"]
    for (label, values), color in zip(series, ("blue","gold")):
        coords = " ".join(f"({cat},{value:.8g})" for cat, value in zip(categories,values))
        lines.extend([r"\addplot[fill=" + color + ",draw=none,bar shift=" + ("-10pt" if color=="blue" else "10pt") + "] coordinates {" + coords + "};",
                      r"\addlegendentry{" + label + "}"])
    lines.append(r"\end{axis}\end{tikzpicture}\end{document}")
    tex = work / f"{name}.tex"
    tex.write_text("\n".join(lines))
    subprocess.run(["pdflatex","-interaction=nonstopmode","-halt-on-error",tex.name],cwd=work,
                   check=True,stdout=subprocess.DEVNULL)
    pdf = Path("benchmarks") / f"{name}.pdf"
    shutil.copyfile(tex.with_suffix(".pdf"), pdf)
    subprocess.run(["pdftoppm","-r","145","-singlefile","-png",str(pdf),str(pdf.with_suffix(""))],check=True)


def make_charts(summaries, shaders):
    chart("gpu-time",r"Mean dispatch time ($\mu$s)",[s["quality"].title() for s in summaries],
          [("Translated RDNA2",[1000*s["translated_gpu_ms"] for s in summaries]),
           ("Direct HLSL",[1000*s["reference_gpu_ms"] for s in summaries])],0)
    chart("shader-sizes","Binary size (KiB)",[s["demo"].title() for s in shaders],
          [("RDNA2 text",[s["rdna2_bytes"]/1024 for s in shaders]),
           ("DXIL container",[s["dxil_bytes"]/1024 for s in shaders])],2)
