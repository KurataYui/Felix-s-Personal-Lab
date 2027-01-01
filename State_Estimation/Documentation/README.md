# Documentation

My study guide brings together the theory from my handwritten notes and the synthetic MATLAB results. Version 0.3 is the current LaTeX source; the last compiled PDF is version 0.2.

To compile locally using a standard TeX Live installation, open this folder (so the paths to the neighboring experiment folders resolve) and run:

```bash
pdflatex Kalman_Filter_Study_Guide_v0.3.tex
pdflatex Kalman_Filter_Study_Guide_v0.3.tex
```

Keep `01_Scalar_KF/Results`, `02_Matrix_KF/Results` and `03_Multisensor_KF/Results` in their current relative locations. Do not upload LaTeX build auxiliaries such as .aux or .log. If using Overleaf, import the entire State_Estimation tree and set the document in Documentation as the main document; if paths do not resolve, compile locally as above.
