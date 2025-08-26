# Pre-division TCF1 downregulation determines long-term effector and memory CD8 T cell fates
Scripts related to the analysis of the bulk RNA-seq and ATAC-seq datasets from Favret et at. 


![](WCM_MB_LOGO_HZSS1L_CLR_RGB_new.png)

## DATA AVAILABILITY

* Sequencing reads and processed (raw and normalized counts) can be downloaded from **GEO: **.

## DATA ANALYSIS

- **ATAC-seq upstream process**. [atac_script](https://github.com/abcwcm/Favret2025//blob/main/scripts/atac.mk)

- **RNA-seq upstream process**. [rna_script](https://github.com/abcwcm/Favret2025//blob/main/scripts/rnaseq.mk)

- **Peak atlas creation**. [atlas_script](https://github.com/abcwcm/Favret2025//blob/main/scripts/runDiffBind.R)

- **ATAC-SEQ data analysis**. From consensus peak atlas, script that shows how to correct for batch effect, run Differiential peak accessibility analysis using DESeq2 and compare number open and close peaks between time points. Extended Figure 4A, Figure 5B. [ATAC_script](https://github.com/abcwcm/Favret2025//blob/main/scripts/ATACseq_batch_corrected.Rmd)

- **TCF1 atlas**. TCF1 ChIP data was downloaded from GSE16467031 and then our peak atlas was subset using this ChIP data selecting maximum gap distance of 500 bp between peaks. Motif enrichment analysis was then run in this subset atlas using HOMER and JASPAR2024 database. Peaks containing TCF1 (JASPAR MA0769.336) motif were identified to generate a TCF1 ChIP+motif+ peak atlas. Using this atlas, we run supervised clustering and PCA analysis. Figure 5C-D. [TC1_atlas_script](https://github.com/abcwcm/Favret2025//blob/main/scripts/tcf1_atlas.Rmd)

- **RNA-SEQ data analysis**. Starting from gene raw counts, script that shows how to correct for batch effect and run LRT analysis followed by subsetting in genes containing the TCF1 ChIP+motif+ peaks. Figure 5G, Extended Data Figure 4D. [RNA_script](https://github.com/abcwcm/Favret2025//blob/main/scripts/rnaseq_batch_corrected.Rmd)
