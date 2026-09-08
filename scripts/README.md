# Pre-division TCF1 downregulation determines long-term effector and memory CD8 T cell fates
Scripts related to the analysis of the bulk RNA-seq and ATAC-seq datasets from Favret et at. 


![](WCM_MB_LOGO_HZSS1L_CLR_RGB_new.png)

## DATA AVAILABILITY

* Sequencing raw reads and processed files can be downloaded from **GEO: GSE306736** and **GEO: GSE306744**.

## DATA ANALYSIS

- **ATAC-seq upstream process**. Make file to align the reads to the reference genome with BWA-backtrack, filter the unmapped reads, improperly paired reads, nonunique reads, and duplicates with samtools and Broad Institute’s Picard tools and identify the regions of open chromatin with MACS2. [atac_script](https://github.com/abcwcm/Favret2025//blob/main/scripts/atac.mk)

- **RNA-seq upstream process**. Make file to perform adaptor trimming with TrimGalore, mapp the reads with STAR and count the fragments per gene with featureCounts.[rna_script](https://github.com/abcwcm/Favret2025//blob/main/scripts/rnaseq.mk)

- **Peak atlas creation**. [atlas_script](https://github.com/abcwcm/Favret2025//blob/main/scripts/runDiffBind.R)

- **ATAC-SEQ data analysis**. From consensus peak atlas, script that shows how to correct for batch effect and run Differiential peak accessibility analysis using DESeq2. Script that creates; Extended Figure 5A, Figure 5B. [ATAC_script](https://github.com/abcwcm/Favret2025//blob/main/scripts/ATACseq_batch_corrected.Rmd)

- **TCF1 atlas**. With TCF1 ChIP data downloaded from GSE16467031 subset our peak atlas based on the intersection of peaks between both datasets and run motif enrichment analysis using HOMER and JASPAR2024 database. Peaks containing TCF1 (JASPAR MA0769.336) motif were identified to generate a TCF1 ChIP+motif+ peak atlas. Script that creates; Figure 5C-D. [TC1_atlas_script](https://github.com/abcwcm/Favret2025//blob/main/scripts/tcf1_atlas.Rmd)

- **RNA-SEQ data analysis**. Starting from gene raw counts, script that shows how to correct for batch effect and run LRT analysis followed by subsetting on genes containing the TCF1 ChIP+motif+ peaks. Script that creates; Figure 5G, Extended Data Figure 5B and Extended Data Figure 5E. [RNA_script](https://github.com/abcwcm/Favret2025//blob/main/scripts/rnaseq_batch_corrected.Rmd).
