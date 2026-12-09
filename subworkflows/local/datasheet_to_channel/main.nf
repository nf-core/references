workflow DATASHEET_TO_CHANNEL {
    take:
    datasheet // channel: [meta, fasta]
    tools // List: Can contain any combination of tools of the list of available tools, or just no_tools
    published_dir // String: Output directory whose already published indexes are not built again, null to build them all

    main:
    // All the files and meta data are contained in the meta map (except for fasta)
    // They are extracted out of the meta map in their own channel in this subworkflow
    // When adding a new field in the utils_references/schema_references.json, also add it in the meta map
    // And in this script, add a new branch and a new output corresponding to this input
    // And in the emit, add the new output to the channel

    ascat_alleles = datasheet
        .filter { meta, _readme -> meta.ascat_alleles }
        .map { meta, _readme -> [reduceMeta(meta), file(meta.ascat_alleles, checkIfExists: true)] }

    ascat_loci = datasheet
        .filter { meta, _readme -> meta.ascat_loci }
        .map { meta, _readme -> [reduceMeta(meta), file(meta.ascat_loci, checkIfExists: true)] }

    ascat_loci_gc = datasheet
        .filter { meta, _readme -> meta.ascat_loci_gc }
        .map { meta, _readme -> [reduceMeta(meta), file(meta.ascat_loci_gc, checkIfExists: true)] }

    ascat_loci_rt = datasheet
        .filter { meta, _readme -> meta.ascat_loci_rt }
        .map { meta, _readme -> [reduceMeta(meta), file(meta.ascat_loci_rt, checkIfExists: true)] }

    chr_dir = datasheet
        .filter { meta, _readme -> meta.chr_dir }
        .map { meta, _readme -> [reduceMeta(meta), file(meta.chr_dir, checkIfExists: true)] }

    intervals_bed = datasheet
        .filter { meta, _readme -> meta.intervals_bed }
        .map { meta, _readme -> [reduceMeta(meta), file(meta.intervals_bed, checkIfExists: true)] }

    fasta_entries = datasheet
        .filter { meta, _readme -> meta.fasta }
        .map { meta, _readme ->
            def meta_extra = record(run_bismark_bowtie2_combined: meta.bismark_bowtie2_combined_index || isPublished(published_dir, meta, 'Sequence/BismarkCombinedIndex/*/Bowtie2/') ? false : true)
            meta_extra += record(run_bismark_hisat2_combined: meta.bismark_hisat2_combined_index || isPublished(published_dir, meta, 'Sequence/BismarkCombinedIndex/*/Hisat2/') ? false : true)
            meta_extra += record(run_bowtie1: meta.bowtie1_index || isPublished(published_dir, meta, 'Sequence/BowtieIndex/') ? false : true)
            meta_extra += record(run_bowtie2: meta.bowtie2_index || isPublished(published_dir, meta, 'Sequence/Bowtie2Index/') ? false : true)
            meta_extra += record(run_bwamem1: meta.bwamem1_index || isPublished(published_dir, meta, 'Sequence/BWAIndex/') ? false : true)
            meta_extra += record(run_bwamem2: meta.bwamem2_index || isPublished(published_dir, meta, 'Sequence/BWAmem2Index/') ? false : true)
            meta_extra += record(run_bwamem3meth: meta.bwamem3meth_index || isPublished(published_dir, meta, 'Sequence/BWAmem3MethIndex/') ? false : true)
            meta_extra += record(run_bwameth: meta.bwameth_index || isPublished(published_dir, meta, 'Sequence/BwamethIndex/') ? false : true)
            meta_extra += record(run_createsequencedictionary: meta.fasta_dict ? false : true)
            meta_extra += record(run_dragmap: meta.dragmap_hashtable || isPublished(published_dir, meta, 'Sequence/dragmap/') ? false : true)
            meta_extra += record(run_faidx: meta.fasta_fai && (meta.fasta_sizes || !('sizes' in tools)) ? false : true)
            meta_extra += record(run_hisat2: meta.hisat2_index || isPublished(published_dir, meta, "Sequence/Hisat2Index/${annotationDir(meta)}") ? false : true)
            meta_extra += record(run_intervals: meta.intervals_bed ? false : true)
            meta_extra += record(run_kallisto: meta.kallisto_index || isPublished(published_dir, meta, "Sequence/KallistoIndex/${annotationDir(meta)}") ? false : true)
            meta_extra += record(run_msisensorpro: meta.msisensorpro_list || isPublished(published_dir, meta, 'Annotation/msisensorpro/') ? false : true)
            meta_extra += record(run_rsem: meta.rsem_index || isPublished(published_dir, meta, "Sequence/RSEMIndex/${annotationDir(meta)}") ? false : true)
            meta_extra += record(run_rsem_make_transcript_fasta: meta.transcript_fasta ? false : true)
            meta_extra += record(run_salmon: meta.salmon_index || isPublished(published_dir, meta, "Sequence/SalmonIndex/${annotationDir(meta)}") ? false : true)
            meta_extra += record(run_star: meta.star_index || isPublished(published_dir, meta, "Sequence/STARIndex/${annotationDir(meta)}") ? false : true)
            meta_extra += record(run_snapaligner: meta.snapaligner_index || isPublished(published_dir, meta, 'Sequence/snap/') ? false : true)
            // Add species-specific STAR parameters if present
            if (meta.star_sjdbOverhang) {
                meta_extra += record(star_sjdbOverhang: meta.star_sjdbOverhang)
            }
            if (meta.star_genomeSAindexNbases) {
                meta_extra += record(star_genomeSAindexNbases: meta.star_genomeSAindexNbases)
            }
            [reduceMeta(meta) + meta_extra, meta.fasta]
        }

    fasta = fasta_entries
        .filter { _meta, fasta_ -> !(fasta_ instanceof List) }
        .map { meta, fasta_ -> [meta, fasta_.contains('ncbi.nlm.nih.gov') ? fasta_ : file(fasta_, checkIfExists: true)] }

    // One entry per file of a fasta list, fasta_parts is the number of files to concatenate
    fasta_parts = fasta_entries
        .filter { _meta, fasta_ -> fasta_ instanceof List }
        .flatMap { meta, fasta_ -> fasta_.collect { fasta_part -> [meta + record(fasta_parts: fasta_.size()), file(fasta_part, checkIfExists: true)] } }

    fasta_dict = datasheet
        .filter { meta, _readme -> meta.fasta_dict }
        .map { meta, _readme -> [reduceMeta(meta), meta.fasta_dict] }

    fasta_fai = datasheet
        .filter { meta, _readme -> meta.fasta_fai }
        .map { meta, _readme ->
            def meta_extra = record(run_intervals: meta.intervals_bed ? false : true)
            [reduceMeta(meta) + meta_extra, file(meta.fasta_fai, checkIfExists: true)]
        }

    fasta_sizes = datasheet
        .filter { meta, _readme -> meta.fasta_sizes }
        .map { meta, _readme -> [reduceMeta(meta), meta.fasta_sizes] }

    gff = datasheet
        .filter { meta, _readme -> meta.gff }
        .map { meta, _readme ->
            def meta_extra = record(run_gffread: meta.fasta && !meta.gtf ?: false)
            meta_extra += record(run_hisat2: meta.splice_sites ? false : true)
            [reduceMeta(meta) + meta_extra, meta.gff.contains('ncbi.nlm.nih.gov') ? meta.gff : file(meta.gff, checkIfExists: true)]
        }

    gtf = datasheet
        .filter { meta, _readme -> meta.gtf }
        .map { meta, _readme ->
            def meta_extra = record(run_hisat2: meta.splice_sites ? false : true)
            [reduceMeta(meta) + meta_extra, meta.gtf.contains('ncbi.nlm.nih.gov') ? meta.gtf : file(meta.gtf, checkIfExists: true)]
        }

    splice_sites = datasheet
        .filter { meta, _readme -> meta.splice_sites }
        .map { meta, _readme -> [reduceMeta(meta), file(meta.splice_sites, checkIfExists: true)] }

    transcript_fasta = datasheet
        .filter { meta, _readme -> meta.transcript_fasta }
        .map { meta, _readme ->
            def meta_extra = record(run_hisat2: meta.hisat2_index || isPublished(published_dir, meta, "Sequence/Hisat2Index/${annotationDir(meta)}") ? false : true)
            meta_extra += record(run_kallisto: meta.kallisto_index || isPublished(published_dir, meta, "Sequence/KallistoIndex/${annotationDir(meta)}") ? false : true)
            meta_extra += record(run_rsem: meta.rsem_index || isPublished(published_dir, meta, "Sequence/RSEMIndex/${annotationDir(meta)}") ? false : true)
            meta_extra += record(run_salmon: meta.salmon_index || isPublished(published_dir, meta, "Sequence/SalmonIndex/${annotationDir(meta)}") ? false : true)
            meta_extra += record(run_star: meta.star_index || isPublished(published_dir, meta, "Sequence/STARIndex/${annotationDir(meta)}") ? false : true)
            [reduceMeta(meta) + meta_extra, file(meta.transcript_fasta, checkIfExists: true)]
        }

    // HANDLING OF VCF
    // VCF fields can be a single path or a list of paths, with an optional
    // parallel list of indexes (null entries mean the index needs to be built)

    dbsnp = toVcfChannel(datasheet, 'dbsnp')

    germline_resource = toVcfChannel(datasheet, 'germline_resource')

    known_indels = toVcfChannel(datasheet, 'known_indels')

    known_snps = toVcfChannel(datasheet, 'known_snps')

    pon = toVcfChannel(datasheet, 'pon')

    vcf = channel.empty()
        .mix(
            dbsnp,
            germline_resource,
            known_indels,
            known_snps,
            pon,
        )

    emit:
    ascat_alleles    = ascat_alleles // channel: [meta, *.ascat_alleles.txt]
    ascat_loci       = ascat_loci // channel: [meta, *.ascat_loci.txt]
    ascat_loci_gc    = ascat_loci_gc // channel: [meta, *.ascat_loci_gc.txt]
    ascat_loci_rt    = ascat_loci_rt // channel: [meta, *.ascat_loci_rt.txt]
    chr_dir          = chr_dir // channel: [meta, *.chr_dir]
    intervals_bed    = intervals_bed // channel: [meta, *.bed]
    fasta            = fasta // channel: [meta, *.f(ast|n)?a]
    fasta_parts      = fasta_parts // channel: [meta, *.f(ast|n)?a], one per file of a fasta list
    fasta_dict       = fasta_dict // channel: [meta, *.f(ast|n)?a.dict]
    fasta_fai        = fasta_fai // channel: [meta, *.f(ast|n)?a.fai]
    fasta_sizes      = fasta_sizes // channel: [meta, *.f(ast|n)?a.sizes]
    gff              = gff // channel: [meta, gff]
    gtf              = gtf // channel: [meta, gtf]
    splice_sites     = splice_sites // channel: [meta, *.splice_sites.txt]
    transcript_fasta = transcript_fasta // channel: [meta, *.transcripts.fasta]
    vcf              = vcf // channel: [meta, *.vcf.gz]
}

/*
~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
    UTILITY FUNCTIONS
~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
*/

// Only keep the actual meta data in the meta map
// Add a field here if it is a relevant meta data
def reduceMeta(meta_) {
    record(
        id: meta_.id,
        genome: meta_.genome,
        reference_source: meta_.reference_source,
        annotation_version: meta_.annotation_version,
        species: meta_.species,
    )
}

// Whether any version of an index is already published in published_dir, under dir of this genome
def isPublished(published_dir, meta, dir) {
    return published_dir && files("${published_dir}/${meta.species}/${meta.reference_source}/${meta.genome}/${dir}**")
}

// Annotation version folder of a published path, empty when the annotation version is unknown
def annotationDir(meta) {
    return meta.annotation_version == 'unknown' ? '' : "${meta.annotation_version}/"
}

// Build a [meta, vcf] channel for one VCF type
// The datasheet field can hold a single path or a list of paths
// Indexes are paired positionally, a null or missing entry means the index has to be built
def toVcfChannel(datasheet, type) {
    def vcf_key = "vcf_${type}_vcf"
    def tbi_key = "vcf_${type}_vcf_tbi"
    def source_key = "vcf_${type}_vcf_source"
    datasheet
        .filter { meta, _readme -> meta[vcf_key] }
        .flatMap { meta, _readme ->
            def vcfs = meta[vcf_key] instanceof List ? meta[vcf_key] : [meta[vcf_key]]
            def tbis = !meta[tbi_key] ? [] : meta[tbi_key] instanceof List ? meta[tbi_key] : [meta[tbi_key]]
            vcfs.withIndex().collect { vcf_, i ->
                def meta_extra = record(run_tabix: i >= tbis.size() || !tbis[i])
                meta_extra += record(type: type, annotation_source: meta[source_key])
                [reduceMeta(meta) + meta_extra, file(vcf_, checkIfExists: true)]
            }
        }
}
