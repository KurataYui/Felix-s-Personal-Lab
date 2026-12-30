# Documentation

The PDF is the compiled study guide. The LaTeX source includes the theory developed from the handwritten material and the synthetic MATLAB results.

To compile locally using a standard TeX Live installation, open this folder (so the paths to the neighboring experiment folders resolve) and run:

```bash
pdflatex Kalman_Filter_Study_Guide_v0.2.tex
pdflatex Kalman_Filter_Study_Guide_v0.2.tex
```

Keep `01_Scalar_KF/Results` and `02_Matrix_KF/Results` in their current relative locations. Do not upload LaTeX build auxiliaries such as .aux or .log. If using Overleaf, import the entire State_Estimation tree and set the document in Documentation as the main document; if paths do not resolve, compile locally as above.
