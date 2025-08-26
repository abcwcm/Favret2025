# make -n fastqc
# make -n gene.counts.txt
.SECONDEXPANSION:
.SECONDARY:
.DELETE_ON_ERROR:

### SYSTEM TOOLS
LN = ln
MV = mv
CAT = cat
MKDIR = mkdir
ECHO = echo
CP = cp
CD = cd
TOUCH = touch

### USER TOOLS
STAR =~/miniconda3/envs/mary_philip_atac/bin/STAR # v2.7.9a
SAMTOOLS = /programs/samtools-1.15.1-r/bin/samtools # v1.15.1
FEATURE_COUNTS = ~/miniconda3/envs/mary_philip_atac/bin/featureCounts # v2.0.1
JAVA = /usr/bin/java # v13.0.2
FASTQC = ~/miniconda3/envs/mary_philip_atac/bin/fastqc # v0.11.8
QORTS =  /local/storage/maa7095/Softwares/QoRTs-STABLE.jar# v1.3.6
BAM_COVERAGE = ~/miniconda3/envs/mary_philip_atac/bin/bamCoverage # v3.5.1
MULTIQC = ~/miniconda3/envs/mary_philip_atac/bin/multiqc #v1.12

### REFERENCES
REFERENCE =  /local/storage/maa7095/references/mouse/GRCm38.p6_M25/
REFERENCE_FA = /local/storage/maa7095/references/mouse/GRCm38.p6_M25/GRCm38.primary_assembly.genome.fa
ANNOTATION =  /local/storage/maa7095/references/mouse/GRCm38.p6_M25/gencode.vM25.annotation.gtf

### PARAMETERS
STAR_OPTIONS = --runThreadN 8 \
--runMode alignReads \
--outSAMstrandField intronMotif  \
--outFilterIntronMotifs RemoveNoncanonicalUnannotated  \
--outFilterType BySJout \
--outReadsUnmapped None \
--outSAMtype BAM SortedByCoordinate \
--genomeDir $(REFERENCE) \
--limitBAMsortRAM 20000000000 \
--readFilesCommand zcat

FEATURECOUNTS_OPTIONS = -T 12

lc = $(subst A,a,$(subst B,b,$(subst C,c,$(subst D,d,$(subst E,e,$(subst F,f,$(subst G,g,$(subst H,h,$(subst I,i,$(subst J,j,$(subst K,k,$(subst L,l,$(subst M,m,$(subst N,n,$(subst O,o,$(subst P,p,$(subst Q,q,$(subst R,r,$(subst S,s,$(subst T,t,$(subst U,u,$(subst V,v,$(subst W,w,$(subst X,x,$(subst Y,y,$(subst Z,z,$1))))))))))))))))))))))))))


### DO NOT EDIT BELOW THIS LINE UNLESS YOU KNOW WHAT YOU ARE DOING
FASTQFILES :=  $(wildcard *_R1_00?*.fastq.gz)
SAMPLES := $(sort $(foreach a,$(FASTQFILES),$(firstword $(subst _, ,$a))))

all: fastqc multiqc merged_bam gene_counts qc_data 
fastqc: $(patsubst %.fastq.gz,%_fastqc.zip.fastqc.done,$(wildcard *_R1_00?.fastq.gz))
multiqc: multiqc_report.html
first_pass: $(FASTQFILES:.fastq.gz=.1p.Aligned.sortedByCoord.out.bam) $(FASTQFILES:.fastq.gz=.1p.SJ.out.tab)
merged_bam: $(addsuffix .merged.bam, $(SAMPLES))
gene_counts: gene.counts.txt #$(addsuffix .gene.counts, $(SAMPLES)) 
qc_data: $(addprefix ./qc/, $(addsuffix /QC.summary.txt, $(SAMPLES)))

samples:
	@echo $(SAMPLES)

### MERGE FASTQ FILES BY SAMPLE NAME
find-fastq-files = $(sort $(filter $1_% , $(FASTQFILES)))

define merge-fastq-files
$1.fastq.gz: $(call find-fastq-files,$1)
	$$(if $$(findstring 1, $$(words $$^)),$$(LN) -fs $$^ $$@,$(CAT) $$^ >> $$@)
endef

$(foreach s,$(LANES),$(eval $(call merge-fastq-files,$s)))
	
### FASTQC 
%_fastqc.zip.fastqc.done: %.fastq.gz $$(subst R1,R2,%.fastq.gz)
	$(FASTQC) $^ && $(TOUCH) $@

%_fastqc.zip.fastqc.done: %.fastq.gz
	$(FASTQC) $< && $(TOUCH) $@.fastqc.done

### MULTIQC HTML REPORT
multiqc_report.html: $(addsuffix .fastqc.done, $(patsubst %.fastq.gz,%_fastqc.zip,$(wildcard *_R1_00?.fastq.gz))) 
	$(MULTIQC) .
	
### FIRST PASS ALIGNMENT
%.1p.Aligned.sortedByCoord.out.bam %.1p.SJ.out.tab: %.fastq.gz $$(subst _R1,_R2,%.fastq.gz)
	$(STAR) --genomeLoad LoadAndKeep --readFilesIn $^ --outFileNamePrefix $*.1p. $(STAR_OPTIONS)

%.1p.Aligned.sortedByCoord.out.bam %.1p.SJ.out.tab: %.fastq.gz
	$(STAR) --genomeLoad LoadAndKeep --readFilesIn $< --outFileNamePrefix $*.1p. $(STAR_OPTIONS)

### MERGE BAM FILES BY SAMPLE NAME
find-bam-files = $(sort $(filter $1_% , $(FASTQFILES:.fastq.gz=.1p.Aligned.sortedByCoord.out.bam)))

define merge-bam-files
$1.merged.bam: $(call find-bam-files,$1)
	$$(if $$(filter 1, $$(words $$^)),$$(LN) -fs $$^ $$@,$(SAMTOOLS) merge -f $$@ $$^)
endef

$(foreach s,$(SAMPLES),$(eval $(call merge-bam-files,$s)))

### INDEX BAM FILE
%.merged.bam.bai: %.merged.bam
	$(SAMTOOLS) index $<

### COUNT READS PER GENE
%.gene.counts : %.merged.bam
	file_arr=(./$**R2*.fastq.gz) && if [ -f $${file_arr[0]} ] ; then $(FEATURE_COUNTS) $(FEATURECOUNTS_OPTIONS) -p -g "gene_name" -a $(ANNOTATION) -o $@  $< ; else $(FEATURE_COUNTS) $(FEATURECOUNTS_OPTIONS)  -g "gene_name" -a $(ANNOTATION) -o $@  $< ; fi

### MERGED GENE COUNTS
gene.counts.txt: $(addsuffix .merged.bam, $(SAMPLES))
	file_arr=(./$**R2*.fastq.gz) && if [ -f $${file_arr[0]} ] ; then $(FEATURE_COUNTS) $(FEATURECOUNTS_OPTIONS)  -p -g "gene_name" -a $(ANNOTATION) -o $@  $^ ; else $(FEATURE_COUNTS) $(FEATURECOUNTS_OPTIONS)  -g "gene_name" -a $(ANNOTATION) -o $@  $^ ; fi

### QC
./qc/%/QC.summary.txt: %.merged.bam
	file_arr=(./$*_*R2*.fastq.gz) && $(MKDIR) -p ./qc/$* && raw=$$(echo $$(zcat $*_*R1*.fastq.gz | wc -l)/4 | bc) && if [ -f $${file_arr[0]}  ] ; then $(JAVA) -Xmx160G -jar $(QORTS) QC --seqReadCt $$(echo $$raw) $< $(ANNOTATION) ./qc/$* ; else $(JAVA) -Xmx160G -jar $(QORTS) QC --singleEnded --seqReadCt $$(echo $$raw) $< $(ANNOTATION) ./qc/$* ; fi
