### RUN merge_fastq_lanes FIRST
### THEN RUN make merged_bam

.SECONDEXPANSION:
.SECONDARY:
.DELETE_ON_ERROR:

### SYSTEM TOOLS
SHELL = /bin/bash
LN = /bin/ln
MV = /bin/mv
CAT = /bin/cat
MKDIR = /bin/mkdir
ECHO = /bin/echo
CP = /bin/cp
CD = cd
SOURCE = source
AWK = /bin/awk
SORT = /bin/sort
UNIQ = /usr/bin/uniq
GZIP = /bin/gzip
ZCAT = /bin/zcat
GREP = /bin/grep
EGREP = /bin/egrep
SHUF = /usr/bin/shuf
SORT = /bin/sort
SED = /bin/sed
CUT = /bin/cut
PASTE = /usr/bin/paste

### USER TOOLS
#BWA_PIPELINE_INIT = /zenodotus/abc/scratch/paz2005/epicore_bwa.git/bin/init.sh
#BWA_PIPELINE = /zenodotus/abc/scratch/paz2005/epicore_bwa.git/bin/bwa-aligner.sh
BWA = ~/miniconda3/envs/mary_philip_atac/bin/bwa #v0.7.17
SAMTOOLS = ~/miniconda3/envs/mary_philip_atac/bin/samtools  #v 1.6
PYTHON = ~/miniconda3/envs/mary_philip_atac/bin/python  #v 3.7.16 
JAVA =/usr/bin/java # v 1.8.0_171
PICARD = ~/miniconda3/envs/mary_philip_atac/bin/picard #3.0.0
FASTQC = ~/miniconda3/envs/mary_philip_atac/bin/fastqc #  v0.11.7
RSCRIPT = /programs/R-4.0.5-r9/bin/Rscript #v 3.4.3
R = /programs/R-4.0.5-r9/bin/R #v 3.4.3
BEDTOOLS = ~/miniconda3/envs/mary_philip_atac/bin/bedtools #v2.27.1
MACS2 = ~/miniconda3/envs/mary_philip_atac/bin/macs2# 2.2.6
BAM_COVERAGE = ~/miniconda3/envs/mary_philip_atac/bin/bamCoverage #v3.5.1
PLOT_COVERAGE =  ~/miniconda3/envs/mary_philip_atac/bin/plotCoverage  #v33.5.1
MULTI_BAM_SUMMARY = ~/miniconda3/envs/mary_philip_atac/bin/multiBamSummary  #v3.5.1
PLOT_CORRELATION = ~/miniconda3/envs/mary_philip_atac/bin/plotCorrelation  #v3.5.1
BAM_PE_FRAGMET_SIZE = ~/miniconda3/envs/mary_philip_atac/bin/bamPEFragmentSize  #v3.5.1
TRIM_GALORE = ~/miniconda3/envs/mary_philip_atac/bin/trim_galore #v0.6.10


### REFERENCES
ANNOTATION = /local/storage/maa7095/references/mouse/GRCm38.p6_M25/gencode.vM25.annotation.gtf
REFERENCE_DIR = /local/storage/maa7095/references/mouse/GRCm38.p6_M25/BWA
REFERENCE_PREFIX = GRCm38.primary_assembly.genome.fa
REFERENCE_FA = /local/storage/maa7095/references/mouse/GRCm38.p6_M25/BWA/GRCm38.primary_assembly.genome.fa
REFERENCE_INFO = /local/storage/maa7095/references/mouse/GRCm38.p6_M25/BWA/GRCm38.primary_assembly.genome.fa.fai
BLACKLIST_REGIONS = /local/storage/maa7095/references/blacklist_regions/mm10-blacklist.v2.bed

### OPTIONS
SHIFT_SIZE = -75
EXT_SIZE = 150
PVAL_THRES = 0.01
NEG_LOG10_QVAL_THRES = 2
BAM_COVERAGE_NRM_TO_1X = 2652783500  # GRCm38 https://deeptools.readthedocs.io/en/develop/content/feature/effectiveGenomeSize.html
EFFECTIVE_GENOME_SIZE = 1.87e9 # mouse https://pypi.org/project/MACS2/

### HElPER FUNCTIONS 
lc = $(subst A,a,$(subst B,b,$(subst C,c,$(subst D,d,$(subst E,e,$(subst F,f,$(subst G,g,$(subst H,h,$(subst I,i,$(subst J,j,$(subst K,k,$(subst L,l,$(subst M,m,$(subst N,n,$(subst O,o,$(subst P,p,$(subst Q,q,$(subst R,r,$(subst S,s,$(subst T,t,$(subst U,u,$(subst V,v,$(subst W,w,$(subst X,x,$(subst Y,y,$(subst Z,z,$1))))))))))))))))))))))))))

### DO NOT EDIT BELOW THIS LINE UNLESS YOU KNOW WHAT YOU ARE DOING
MKFILE_PATH := $(abspath $(lastword $(MAKEFILE_LIST)))
CURRENT_DIR := $(patsubst %/,%,$(dir $(MKFILE_PATH)))
FASTQFILES := $(wildcard *_R1*.fastq.gz)
SAMPLES := $(sort $(foreach a,$(FASTQFILES),$(firstword $(subst _, ,$a))))
FLOWCELLS := $(sort $(join $(foreach a,$(FASTQFILES),$(firstword $(subst _, ,$a))), $(addprefix _, $(foreach a,$(FASTQFILES),$(word 2, $(subst _, ,$a))))))
BARCODES :=  $(sort $(join $(join $(foreach a,$(FASTQFILES),$(firstword $(subst _, ,$a))), $(addprefix _, $(foreach a,$(FASTQFILES),$(word 2, $(subst _, ,$a))))), $(addprefix _, $(foreach a,$(FASTQFILES),$(word 3, $(subst _, ,$a))))))
LANES := $(sort $(join $(join $(join $(foreach a,$(FASTQFILES),$(firstword $(subst _, ,$a))), $(addprefix _, $(foreach a,$(FASTQFILES),$(word 2, $(subst _, ,$a))))), $(addprefix _, $(foreach a,$(FASTQFILES),$(word 3, $(subst _, ,$a))))), $(addprefix _, $(foreach a,$(FASTQFILES),$(word 4, $(subst _, ,$a))))))
MERGED_BAMS := $(foreach a,$(SAMPLES), $(addsuffix $a.maxL.bam, $(addsuffix /,$a)) )
FASTQFILES := $(shell find *_R1_*.fastq.gz)
R2_FASTQFILES := $(wildcard *_R2_*.fastq.gz)  

### TARGETS
default: final_bam fastqc narrow_peaks filtered_narrow_peaks annotated_narrow base_stats big_wig coverage_plot correlation_pearson.png frag_len_stats correlation_in_peaks
all: fastqc phase1 phase2 phase3 phase4
fastqc: $(patsubst %.fastq.gz,%_fastqc.zip,$(wildcard *_R1_*.fastq.gz))
merge_fastq_lanes: $(addsuffix _R1.fastq.gz, $(SAMPLES)) $(addsuffix _R2.fastq.gz, $(SAMPLES))   
trim_adapters: $(addsuffix _R1_val_1.fq.gz, $(SAMPLES)) $(addsuffix _R2_val_2.fq.gz,$(SAMPLES)) 

phase1: merged_bam filtered_bam mate_fixed_bam dupmarked_bam rmdup_bam rmdup_index flagstat_qc pbc_qc final_bam raw_flagstat idxstat_qc dup_stats final_bam_qc big_wig base_stats coverage_plot correlation_pearson.png frag_len_stats
merged_bam: $(addsuffix _PF.maxL.bam, $(SAMPLES))
raw_flagstat: $(addsuffix _PF.maxL.bam.flagstat.log, $(SAMPLES))   $(addsuffix _PF.maxL.bam.idxstat.log, $(SAMPLES))
filtered_bam: $(addsuffix _PF.filt.srt.bam, $(SAMPLES))
mate_fixed_bam: $(addsuffix _PF.fixmate.bam, $(SAMPLES))
dupmarked_bam: $(addsuffix _PF.dupmark.bam, $(SAMPLES))
dup_stats:  $(addsuffix _PF.dupmark.log, $(SAMPLES))
rmdup_bam: $(addsuffix _PF.rmdup.bam, $(SAMPLES))
final_nmsort_bam: $(addsuffix _PF.final.nmsrt.bam, $(SAMPLES))
rmdup_nmsort_bam: $(addsuffix _PF.rmdup.nmsrt.bam, $(SAMPLES))
rmdup_index: $(addsuffix _PF.rmdup.bam.bai, $(SAMPLES))
final_bam: $(addsuffix _PF.final.bam, $(SAMPLES))
flagstat_qc: $(addsuffix _PF.rmdup.bam.flagstat, $(SAMPLES))
idxstat_qc: $(addsuffix _PF.rmdup.bam.idxstat.log, $(SAMPLES))
final_bam_qc : $(addsuffix _PF.final.bam.idxstat.log, $(SAMPLES))
big_wig: $(addsuffix _normTo1x.bw, $(SAMPLES)) 
base_stats: $(addsuffix .basestats, $(SAMPLES))
coverage_plot: coverage_filteredBams.png
bam_corr_plot: correlation_pearson.png
frag_len_stats: fragLengthsStats_finalBams.txt

phase2: tagalign
tagalign: $(addsuffix _PF.tagalign.gz, $(SAMPLES))


phase3: narrow_peaks filtered_narrow_peaks correlation_in_peaks
narrow_peaks: $(addsuffix _PF.narrowPeak.gz, $(SAMPLES))
filtered_narrow_peaks: $(addsuffix _PF.narrowPeak.filt.gz, $(SAMPLES))
correlation_in_peaks: correlation_readsInPeaks_pearson.png



test:
	@echo $(SAMPLES)

test2:
	@echo $(FASTQFILES)

### RUN FASTQC 
%_fastqc.zip: %.fastq.gz $$(subst R1,R2,%.fastq.gz)
	$(FASTQC)  -j $(JAVA) $^

%_fastqc.zip: %.fastq.gz
	$(FASTQC) $<

### MERGE FASTQ FILES BY SAMPLE NAME
find-fastq-files = $(sort $(filter $1_% , $(FASTQFILES)))
find-r2-fastq-files = $(sort $(filter $1_% , $(R2_FASTQFILES)))

define merge-fastq-files
$1_R1.fastq.gz: $(call find-fastq-files,$1)
	 $$(if $$(filter 1, $$(words $$^)),$$(LN) -fs $$^ $$@,$(CAT) $$^ >> $$@)
$1_R2.fastq.gz: $(call find-r2-fastq-files,$1)
	$$(if $$(filter 1, $$(words $$^)),$$(LN) -fs $$^ $$@,$(CAT) $$^ >> $$@)
endef

$(foreach s,$(SAMPLES),$(eval $(call merge-fastq-files,$s)))   

### PHASE 1
### TRIM ADAPTERS
%_R1_val_1.fq.gz %_R2_val_2.fq.gz: %_R1.fastq.gz %_R2.fastq.gz 
	$(TRIM_GALORE) --phred33 --quality 0 --stringency 5 --length 30  --paired $^ -o ./trimmed/

### ALIGN TO REFERENCE WITH BWA
find-fastq-files = $(sort $(filter $1_% , $(FASTQFILES)))

define align-bam-files
$1_PF.maxL.bam: $(call find-fastq-files,$1)
	$(BWA) aln -t 4 $(REFERENCE_DIR)/$(REFERENCE_PREFIX) $$(notdir $$(wildcard $1*_R1.fastq.gz)) > $$(basename $$(basename $$(wildcard $1*_R1.fastq.gz))).sai ; \
	$(BWA) aln -t 4 $(REFERENCE_DIR)/$(REFERENCE_PREFIX) $$(notdir $$(wildcard $1*_R2.fastq.gz )) > $$(basename $$(basename $$(wildcard $1*_R2.fastq.gz))).sai ; \
	$(BWA) sampe $(REFERENCE_DIR)/$(REFERENCE_PREFIX) $$(basename $$(basename $$(wildcard $1*_R1.fastq.gz))).sai $$(basename $$(basename $$(wildcard $1*_R2.fastq.gz))).sai $$(notdir $$(wildcard $1*_R1.fastq.gz)) $$(notdir $$(wildcard $1*_R2.fastq.gz)) > $1.sam ; \
	$(SAMTOOLS) view -bS $1.sam > $$@ ; \
	$(RM) $1.sam $$(basename $$(basename $$(wildcard $1*_R1.fastq.gz))).sai  $$(basename $$(basename $$(wildcard $1*_R2.fastq.gz))).sai 
endef

$(foreach s,$(SAMPLES),$(eval $(call align-bam-files,$s)))


### CALCUALTE RAW STATS
%_PF.maxL.bam.flagstat: %_PF.maxL.bam
	$(SAMTOOLS) flagstat $< > $@

%_PF.maxL.bam.flagstat.log: %_PF.maxL.bam.flagstat
	$(EGREP) "total|mapped |properly" $< | $(EGREP) -v "with mate" | $(SED) 's/\+ [0-9]*/:/' | $(SED) 's/(/:/' | $(SED) 's/[ \t]*$$//' | $(AWK) -F":" '{OFS="\t";print $$2":",$$1,$$3}' | $(SED) 's/QC.*//' | $(SED) 's/ :/:/g' > $@
	
%_PF.maxL.bam.bai: %_PF.maxL.bam
	$(SAMTOOLS) index $<

%_PF.maxL.bam.idxstat: %_PF.maxL.bam #%_PF.maxL.bam.bai
	$(SAMTOOLS) sort -O bam -T $<.idx.tmp $< > $@.tmp.bam ; $(SAMTOOLS) index $@.tmp.bam ;  $(SAMTOOLS) idxstats $@.tmp.bam > $@ && rm $@.tmp.bam


%_PF.maxL.bam.idxstat.log: %_PF.maxL.bam.idxstat
	$(AWK) '$$1 !~ /chr/ {SUM_SCAFF += $$3}; $$1 ~ /chr/ {SUM_CHR += $$3}; END {OFS="\t"; print "scaffolds (raw)", SUM_SCAFF, SUM_SCAFF/(SUM_SCAFF + SUM_CHR) * 100"%"}' $< >> $@ && $(EGREP) ^chr $< | $(AWK) ' $$1 !~ /chrM/ {SUM_AUTO += $$3}; $$1 ~ /chrM/ {SUM_MITO += $$3} END {OFS="\t"; print "mitochondrial (raw):",SUM_MITO, SUM_MITO/(SUM_AUTO + SUM_MITO) * 100"%"}' > $@

### FILTER AND SORT BAM BY NAME
%_PF.filt.srt.bam: %_PF.maxL.bam
	$(SAMTOOLS) view -q 10 -F 524 -f 2 -u $< | $(SAMTOOLS) sort -n -O bam -T $<.filt.frt.tmp - > $@


### FIX MATE COORDINATES THEN FILTER
%_PF.fixmate.bam: %_PF.filt.srt.bam
	$(SAMTOOLS) fixmate -m -r $< - | $(SAMTOOLS) view -F 1804 -f 2 -u - | $(SAMTOOLS) sort -T $<.filtmate.tmp - > $@

### MARK DUPLICATES
%_PF.dupmark.bam: %_PF.fixmate.bam
	$(SAMTOOLS) markdup -@ 2 $< $@ -s &> $(basename $@).metrics

### CALCULATE PERCENT DUPLICATES
%_PF.dupmark.log: %_PF.dupmark.bam
	$(eval DUPS=$(shell cat $(basename $<).metrics | head -n 4  | tail -n1 | $(CUT) -d ' ' -f 3))
	$(eval TOTAL=$(shell cat $(basename $<).metrics | head -n 3  | tail -n1 | $(CUT) -d ' ' -f 2))
	$(eval PERCENT=$(shell echo $(DUPS)/$(TOTAL)*100 | bc -l))	
	echo -e "duplicated pairs:\t$(DUPS)\t$(PERCENT)%" > $@

### REMOVE DUPLICATES (final)
%_PF.rmdup.bam: %_PF.dupmark.bam
	$(SAMTOOLS) view -F 1804 -f 2 -b $< > $@

### INDEX BAM
%_PF.rmdup.bam.bai: %_PF.rmdup.bam
	$(SAMTOOLS) index $<

### NAME SORT FINAL BAM
%_PF.rmdup.nmsrt.bam: %_PF.rmdup.bam
	$(SAMTOOLS) sort -n -O bam -T $<.rmdup.tmp $< > $@

#### CREATE FINAL BAM WITH CHRM AND SCAFFOLDS REMOVED
%_PF.final.bam: %_PF.rmdup.bam
	$(SAMTOOLS) view -h $< | egrep 'chr[0-9XY]+|^@HD|^@PG|XT:A:U'  | $(SAMTOOLS) view -bS - | $(SAMTOOLS) sort -n -O bam -T $<.final.tmp - > $@.tmp ; $(SAMTOOLS) fixmate -r $@.tmp - | $(SAMTOOLS) view -F 1804 -f 2 -u - | $(SAMTOOLS) sort -T $<.final2.tmp - > $@ && rm $@.tmp

### NAME SORT FINAL BAM
%_PF.final.nmsrt.bam: %_PF.final.bam
	$(SAMTOOLS) sort -n -O bam -T $<.final.nmsrt.tmp $< > $@

### INDEX BAM
%_PF.final.bam.bai: %_PF.final.bam
	$(SAMTOOLS) index $<

### CREATE BIG WIG FILE
%_normTo1x.bw: %_PF.final.bam %_PF.final.bam.bai
	$(BAM_COVERAGE) -b $< -o $@ -bs 10 --normalizeUsing RPGC --effectiveGenomeSize $(BAM_COVERAGE_NRM_TO_1X) --blackListFileName $(BLACKLIST_REGIONS) --ignoreForNormalization chrX chrY --ignoreDuplicates --minFragmentLength 40 -p 1

### CONCATENATE ALL STAT / LOG FILES
%.basestats: %_PF.dupmark.log %_PF.final.bam.idxstat.log  %_PF.maxL.bam.flagstat.log  %_PF.maxL.bam.idxstat.log  %_PF.rmdup.bam.idxstat.log
	$(CAT) $^ |  $(SED) 's/^ *//g' > $@

### CREATE COVERAGE PLOTS
coverage_filteredBams.png: $(addsuffix _PF.final.bam, $(SAMPLES))
	$(PLOT_COVERAGE) --bamfiles $^ --plotFile $@ --labels $(SAMPLES) --blackListFileName $(BLACKLIST_REGIONS) --ignoreDuplicates

### QC FINAL BAM
%_PF.final.bam.idxstat: %_PF.final.bam %_PF.final.bam.bai
	$(SAMTOOLS) idxstats $< > $@

%_PF.final.bam.idxstat.log: %_PF.final.bam.idxstat
	$(AWK) '{SUM_READS += $$3} END {OFS="\t"; print "remaining reads:", SUM_READS,"NA"}' $< > $@
	
### GENERATE FILTERED STATS
%_PF.rmdup.bam.flagstat: %_PF.rmdup.bam %_PF.rmdup.bam.bai
	$(SAMTOOLS) flagstat $< > $@

%_PF.rmdup.bam.idxstat: %_PF.rmdup.bam %_PF.rmdup.bam.bai
	$(SAMTOOLS) idxstats $< > $@

%_PF.rmdup.bam.idxstat.log: %_PF.rmdup.bam.idxstat
	$(AWK) '$$1 !~ /chr/ {SUM_SCAFF += $$3}; $$1 ~ /chr/ {SUM_CHR += $$3}; END {OFS="\t"; print "scaffolds:", SUM_SCAFF, SUM_SCAFF/(SUM_SCAFF + SUM_CHR) * 100"%"}' $< > $@ ; $(EGREP) ^chr $< | $(AWK) ' $$1 !~ /chrM/ {SUM_AUTO += $$3}; $$1 ~ /chrM/ {SUM_MITO += $$3} END {OFS="\t"; print "mitochondrial:", SUM_MITO, SUM_MITO/(SUM_AUTO + SUM_MITO) * 100"%"}' >> $@

### COMPUTE LIBRARY COMPLEXITY
%_PF.rmdup.bam.pbc.qc: %_PF.dupmark.bam
	$(SAMTOOLS) sort -n -T $<.pbc.qc.tmp $< | $(BEDTOOLS) bamtobed -bedpe -i stdin | $(AWK) 'BEGIN{OFS="\t"}{print $$1,$$2,$$3,$$6}' | $(GREP) 'chr' | $(GREP) -v 'chrM' | $(SORT) | $(UNIQ) -c | $(AWK) 'BEGIN{mt=0;m0=0;m1=0;m2=0} ($$1==1){m1=m1+1} ($$1==2){m2=m2+1} {m0=m0+1} {mt=mt+$$1} END{printf "%d\t%d\t%d\t%d\t%f\t%f\t%f\n",mt,m0,m1,m2,m0/mt,m1/m0,m1/m2}' > $@

### PLOT BAM CORRELATION
rawCounts_all.npz: $(addsuffix _PF.final.bam, $(SAMPLES)) 
	$(MULTI_BAM_SUMMARY) bins -b $^ -out $@ --outRawCounts $(basename $@).txt --ignoreDuplicates --blackListFileName $(BLACKLIST_REGIONS)

correlation_pearson.png: rawCounts_all.npz
	$(PLOT_CORRELATION) --corData $< -o $@ -p heatmap --skipZeros -c pearson --skipZeros --plotNumbers --removeOutliers --zMin .5 --outFileCorMatrix $@.corr.matrix.txt

### CALCULATE FRAG LENGTH DISTRIBUTION 
fragLen_%_PF.final.bam.txt: %_PF.final.bam %_PF.final.bam.bai
	$(PYTHON) $(BAM_PE_FRAGMET_SIZE) -b $< --blackListFileName $(BLACKLIST_REGIONS) --outRawFragmentLengths $@

fragLengthsStats_finalBams.txt: $(addsuffix _PF.final.bam.txt, $(addprefix fragLen_, $(SAMPLES)))
	$(PASTE) $^ > $@

### PHASE 2
### CONVERT BAM TO TAG ALIGN
%_PF.tagalign.gz: %_PF.final.bam
	$(BEDTOOLS) bamtobed -i $< | $(AWK) 'BEGIN{OFS="\t"}{$$4="N";$$5="1000";print $0}' | $(GZIP) -c > $@

### TN5 SHIFT TAG ALIGNS
%_PF.tn5.tagalign.gz: %_PF.tagalign.gz
	$(ZCAT) $< | $(AWK) -F $$'\t' 'BEGIN {OFS = FS}{ if ($$6 == "+") {$$2 = $$2 + 4} else if ($$6 == "-") {$$3 = $$3 - 5} print $$0}' | $(GZIP) -c > $@

### PHASE 3
### CALL NARROW PEAKS
%_PF_peaks.narrowPeak: %_PF.tn5.tagalign.gz
	$(MACS2) callpeak -t $< -f BED -n $(basename $(basename $(basename $^))) -g $(EFFECTIVE_GENOME_SIZE) -p $(PVAL_THRES) --nomodel --shift $(SHIFT_SIZE) --extsize $(EXT_SIZE) --SPMR --keep-dup all 
# -B --call-summits

%_PF.narrowPeak.gz: %_PF_peaks.narrowPeak
	$(SORT) -k 8gr,8gr $< | $(AWK) 'BEGIN{OFS="\t"}{$$4="Peak_"NR ; print $$0}' | $(GZIP) -c > $@

%_PF.narrowPeak.filt.gz: %_PF.narrowPeak.gz
	$(BEDTOOLS) intersect -v -a $< -b $(BLACKLIST_REGIONS) | $(AWK) 'BEGIN{OFS="\t"} {if ($$5>1000) $$5=1000; print $$0}' | $(GREP) -P 'chr[0-9XY]+(?!_)' |  $(AWK) 'BEGIN{OFS="\t"} $$9 >= $(NEG_LOG10_QVAL_THRES)' | $(BEDTOOLS) sort -i stdin | $(GZIP) -c > $@

### PLOT CORRELATION BASED ON READS IN PEAKS
peaks_union.bed: $(addsuffix _PF.narrowPeak.filt.gz, $(SAMPLES))
	$(ZCAT) $^ | $(CUT) -f 1-3 | $(SORT) | $(UNIQ) | $(BEDTOOLS) sort -i stdin | $(BEDTOOLS) merge -i stdin > $@
	
readsInPeaks.npz: $(addsuffix _PF.final.bam, $(SAMPLES)) peaks_union.bed
	$(MULTI_BAM_SUMMARY) BED-file -b $(filter-out peaks_union.bed,$^) --BED peaks_union.bed -out $@ --outRawCounts $(basename $@).txt --ignoreDuplicates --blackListFileName $(BLACKLIST_REGIONS) --minFragmentLength 40 --maxFragmentLength 170

correlation_readsInPeaks_pearson.png: readsInPeaks.npz
	$(PLOT_CORRELATION) --corData $< -o $@ -p heatmap -c pearson --skipZeros --plotNumbers --removeOutliers --zMin .5
