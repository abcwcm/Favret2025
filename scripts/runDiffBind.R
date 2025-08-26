library(DiffBind)
library(magrittr)
library(DESeq2)

setwd("/SSD/maa7095/mary_philip/atac_bulk_may23/Work_dir/paper_tcf1_analysis")

DB <- dba(sampleSheet = "atac_decoder_diffBind_june2023.csv", peakCaller = "macs", peakFormat = "narrow", config=data.frame(AnalysisMethod=DBA_DESEQ2))
DB <- dba.blacklist(DB, blacklist=DBA_BLACKLIST_MM10, greylist=FALSE)
DB_consensus<-dba.peakset(DB,consensus=DBA_CONDITION, minOverlap=0.75)
DB_consensus <- dba(DB_consensus,mask=DB_consensus$masks$Consensus,minOverlap=1)
consensus_peaks <- dba.peakset(DB_consensus, bRetrieve=TRUE)
DB <- dba.count(DB,  bUseSummarizeOverlaps=T, bParallel=TRUE, peaks=consensus_peaks)
saveRDS(DB, "mary_tcf1paper_peaks.Rds")

