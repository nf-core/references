#!/usr/bin/env nextflow
/*
~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
    nf-core/references
~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
    Github : https://github.com/nf-core/references
    Website: https://nf-co.re/references
    Slack  : https://nfcore.slack.com/channels/references
----------------------------------------------------------------------------------------
*/

/*
~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
    IMPORT FUNCTIONS / MODULES / SUBWORKFLOWS / WORKFLOWS
~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
*/

include { ARCHIVE_EXTRACT          } from './subworkflows/nf-core/archive_extract'
include { NCBIDATASETSCLI_DATASETS } from './modules/local/ncbidatasetscli/datasets'
include { WRITE_FILE               } from './modules/local/writefile'
include { CONCATENATE_FASTA        } from './subworkflows/local/concatenate_fasta'
include { DATASHEET_TO_CHANNEL     } from './subworkflows/local/datasheet_to_channel'
include { annotationDir            } from './subworkflows/local/datasheet_to_channel'
include { defineToolsList          } from './subworkflows/local/utils_nfcore_references_pipeline'
include { PIPELINE_COMPLETION      } from './subworkflows/local/utils_nfcore_references_pipeline'
include { PIPELINE_INITIALISATION  } from './subworkflows/local/utils_nfcore_references_pipeline'
include { REFERENCES               } from "./workflows/references"

// MULTIQC & versions
include { MULTIQC                  } from './modules/nf-core/multiqc'
include { softwareVersionsToYAML   } from 'plugin/nf-core-utils'
include { methodsDescriptionText   } from './subworkflows/local/utils_nfcore_references_pipeline'
include { paramsSummaryMap         } from 'plugin/nf-schema'

/*
~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
    NAMED WORKFLOWS FOR PIPELINE
~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
*/

// WORKFLOW: Build references depending on type of reference and the tools specified
workflow NFCORE_REFERENCES {
    take:
    references
    tools // list of tools to use to build references
    published_dir // output directory whose already published indexes are not built again, null to build them all

    main:

    ch_datasheet = DATASHEET_TO_CHANNEL(references, tools, published_dir)

    // References that need to be extracted
    // (VCFs are not extracted)
    ascat_alleles_input = need_extract(ch_datasheet.ascat_alleles, 'ascat_alleles')
    ascat_loci_input = need_extract(ch_datasheet.ascat_loci, 'ascat_loci')
    ascat_loci_gc_input = need_extract(ch_datasheet.ascat_loci_gc, 'ascat_loci_gc')
    ascat_loci_rt_input = need_extract(ch_datasheet.ascat_loci_rt, 'ascat_loci_rt')
    chr_dir_input = need_extract(ch_datasheet.chr_dir, 'chr_dir')

    // Files of a fasta list are concatenated into one fasta
    concatenated_fasta = CONCATENATE_FASTA(ch_datasheet.fasta_parts).fasta.map { meta, fasta_ -> [meta + record(reference: 'fasta'), fasta_] }

    fasta_download_input = need_ncbi_download(ch_datasheet.fasta, 'fasta')
    gff_download_input = need_ncbi_download(ch_datasheet.gff, 'gff')
    gtf_download_input = need_ncbi_download(ch_datasheet.gtf, 'gtf')

    ncbi_download_input = fasta_download_input.to_download
        .mix(gff_download_input.to_download, gtf_download_input.to_download)
        .map { meta, _file -> [meta.annotation_version, [meta.reference, meta]] }
        .groupBy()
        .map { acc, entries ->
            def ref_types = entries.collect { entry -> entry[0] }
            def metas = entries.collect { entry -> entry[1] }
            def includes = ref_types
                .collect { reference_ ->
                    reference_ == 'fasta'
                        ? 'genome'
                        : reference_ == 'gff'
                            ? 'gff3'
                            : reference_ == 'gtf' ? 'gtf' : reference_
                }
                .unique()
                .sort()
                .join(',')
            def merged_meta = metas.inject([:]) { a, m -> a + m } + [accession: acc]
            [merged_meta, includes]
        }

    ch_ncbidatasetscli_datasets = NCBIDATASETSCLI_DATASETS(ncbi_download_input)

    fasta_input = need_extract(fasta_download_input.not_downloaded, 'fasta')
    gff_input = need_extract(gff_download_input.not_downloaded, 'gff')
    gtf_input = need_extract(gtf_download_input.not_downloaded, 'gtf')

    // gather all archived references
    archive_to_extract = channel.empty()
        .mix(
            ascat_alleles_input.to_extract,
            ascat_loci_input.to_extract,
            ascat_loci_gc_input.to_extract,
            ascat_loci_rt_input.to_extract,
            chr_dir_input.to_extract,
            fasta_input.to_extract,
            gff_input.to_extract,
            gtf_input.to_extract,
        )

    // Extract references from any archive format
    ch_archive_extract = ARCHIVE_EXTRACT(archive_to_extract)

    // return to the appropriate channels
    extracted_fasta = ch_archive_extract.extracted.filter { meta, _ref -> meta.reference == 'fasta' }
    extracted_gff = ch_archive_extract.extracted.filter { meta, _ref -> meta.reference == 'gff' }
    extracted_gtf = ch_archive_extract.extracted.filter { meta, _ref -> meta.reference == 'gtf' }

    // This is a confidence check
    def assigned_references = ['ascat_alleles', 'ascat_loci', 'ascat_loci_gc', 'ascat_loci_rt', 'chr_dir', 'fasta', 'gff', 'gtf'] as Set
    ch_archive_extract.extracted.filter { meta, _ref -> !(meta.reference in assigned_references) }.view { reference -> log.warn("Non assigned extracted reference: " + reference) }

    // WORKFLOW: Run pipeline
    // Mix the references that were extracted with the references that did not need to be extracted
    // Some references are not extracted because they are usually not stored in an archived format
    // TODO: check if more references need to be extracted
    altliftoverfile = false

    fasta = fasta_input.not_extracted.mix(extracted_fasta, concatenated_fasta, ch_ncbidatasetscli_datasets.fna.map { meta, file -> [meta + record(reference: 'fasta', file: 'fasta'), file] })
    gff = gff_input.not_extracted.mix(extracted_gff, ch_ncbidatasetscli_datasets.gff.map { meta, file -> [meta + record(reference: 'gff', file: 'gff'), file] })
    gtf = gtf_input.not_extracted.mix(extracted_gtf, ch_ncbidatasetscli_datasets.gtf.map { meta, file -> [meta + record(reference: 'gtf', file: 'gtf'), file] })

    ch_references = REFERENCES(
        altliftoverfile,
        fasta,
        ch_datasheet.fasta_fai,
        gff,
        gtf,
        ch_datasheet.splice_sites,
        ch_datasheet.transcript_fasta,
        ch_datasheet.vcf,
        tools,
        params.hisat2_build_memory,
        params.hisat2_skip_splice_sites,
    )

    emit:
    ascat_alleles                  = ch_archive_extract.extracted.filter { meta, _ref -> meta.reference == 'ascat_alleles' }
    ascat_loci                     = ch_archive_extract.extracted.filter { meta, _ref -> meta.reference == 'ascat_loci' }
    ascat_loci_gc                  = ch_archive_extract.extracted.filter { meta, _ref -> meta.reference == 'ascat_loci_gc' }
    ascat_loci_rt                  = ch_archive_extract.extracted.filter { meta, _ref -> meta.reference == 'ascat_loci_rt' }
    bismark_bowtie2_combined_index = ch_references.bismark_bowtie2_combined_index
    bismark_hisat2_combined_index  = ch_references.bismark_hisat2_combined_index
    bowtie1_index                  = ch_references.bowtie1_index
    bowtie2_index                  = ch_references.bowtie2_index
    bwamem1_index                  = ch_references.bwamem1_index
    bwamem2_index                  = ch_references.bwamem2_index
    bwamem3meth_index              = ch_references.bwamem3meth_index
    bwameth_index                  = ch_references.bwameth_index
    chr_dir                        = ch_archive_extract.extracted.filter { meta, _ref -> meta.reference == 'chr_dir' }
    dragmap_hashmap                = ch_references.dragmap_hashmap
    fasta                          = extracted_fasta.mix(concatenated_fasta, ch_ncbidatasetscli_datasets.fna.map { meta, file -> [meta + record(reference: 'fasta', file: 'fasta'), file] })
    fasta_dict                     = ch_references.fasta_dict
    fasta_fai                      = ch_references.fasta_fai
    fasta_sizes                    = ch_references.fasta_sizes
    gff                            = extracted_gff.mix(ch_ncbidatasetscli_datasets.gff.map { meta, file -> [meta + record(reference: 'gff', file: 'gff'), file] })
    gtf                            = ch_references.gtf
    hisat2_index                   = ch_references.hisat2_index
    intervals_bed                  = ch_references.intervals_bed
    kallisto_index                 = ch_references.kallisto_index
    msisensorpro_list              = ch_references.msisensorpro_list
    rsem_index                     = ch_references.rsem_index
    salmon_index                   = ch_references.salmon_index
    snapaligner_index              = ch_references.snapaligner_index
    splice_sites                   = ch_references.splice_sites
    star_index                     = ch_references.star_index
    transcript_fasta               = ch_references.transcript_fasta
    vcf_tbi                        = ch_references.vcf_tbi
}

/*
~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
    RUN MAIN WORKFLOW
~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
*/

params {

    // Path to yaml file containing information about the genome(s) and files to use for building references.
    input: String?

    // The output directory where the results will be saved. You have to use absolute paths to storage on Cloud infrastructure.
    outdir: String?

    // Select a predefined bundle of tools to build references for.
    tools_bundle: String?

    // Specify which tools to build references for.
    tools: String?

    // Specify which tools to skip building references for.
    skip_tools: String?

    // The base path to the reference files
    references_base_path: String?

    // Email address for completion summary.
    email: String?

    // MultiQC report title. Printed as page header, used for filename if not otherwise specified.
    multiqc_title: String?

    // Make --make-unique flag for kallisto index
    kallisto_make_unique: Boolean = false

    // Do not build an index already published in the output directory, whatever its version.
    skip_published: Boolean = false

    // Overwrite files already published in the output directory, except MultiQC and pipeline_info which are always overwritten.
    overwrite_published: Boolean = true

    // Memory threshold for HISAT2 index building. When available process memory meets or exceeds this value, splice sites and exons are used to build a splice-aware index.
    hisat2_build_memory: String = '200.GB'

    // Skip splice site extraction and usage for HISAT2 index building. Useful for prokaryotic genomes where splice sites are not applicable.
    hisat2_skip_splice_sites: Boolean = false

    // Length of donor and acceptor splice site anchors for the STAR splice junction database; typically 1 bp less than read length.
    star_sjdbOverhang: Integer?

    // Length of suffix array pre-indexing string for STAR genome indexing.
    star_genomeSAindexNbases: Integer?

    // Git commit id for Institutional configs.
    custom_config_version: String = 'master'

    // Base directory for Institutional configs.
    custom_config_base: String = 'https://raw.githubusercontent.com/nf-core/configs/master'

    // Institutional config name.
    config_profile_name: String?

    // Institutional config description.
    config_profile_description: String?

    // Institutional config contact information.
    config_profile_contact: String?

    // Institutional config URL link.
    config_profile_url: String?

    // Display version and exit.
    version: Boolean = false

    // Method used to save pipeline results to output directory.
    publish_dir_mode: String = 'copy'

    // Email address for completion summary, only when pipeline fails.
    email_on_fail: String?

    // Send plain-text email instead of HTML.
    plaintext_email: Boolean = false

    // File size limit when attaching MultiQC reports to summary emails.
    max_multiqc_email_size: String = '25.MB'

    // Do not use coloured log outputs.
    monochrome_logs: Boolean = false

    // Custom config file to supply to MultiQC.
    multiqc_config: Path?

    // Custom logo file to supply to MultiQC. File name must also be set in the MultiQC config file
    multiqc_logo: Path?

    // Custom MultiQC yaml file containing HTML including a methods description.
    multiqc_methods_description: Path?

    // Boolean whether to validate parameters against the schema at runtime
    validate_params: Boolean = true

    // Base URL or local path to location of pipeline test dataset files
    modules_testdata_base_path: String = 'https://raw.githubusercontent.com/nf-core/test-datasets/modules/data/'

    // Base URL or local path to location of pipeline test dataset files
    pipelines_testdata_base_path: String = 'https://raw.githubusercontent.com/nf-core/test-datasets/'

    // Suffix to add to the trace report filename. Default is the date and time in the format yyyy-MM-dd_HH-mm-ss.
    trace_report_suffix: String

    // Display the help message.
    help: Boolean = false

    // Display the full detailed help message.
    help_full: Boolean = false

    // Display hidden parameters in the help message (only works when --help or --help_full are provided).
    show_hidden: Boolean = false
}

workflow {

    main:
    def tools = defineToolsList(params.tools_bundle, params.tools, params.skip_tools)

    // SUBWORKFLOW: Run initialisation tasks
    ch_pipeline_initialisation = PIPELINE_INITIALISATION(
        params.version,
        params.validate_params,
        params.monochrome_logs,
        args,
        params.outdir,
        params.input,
        params.help,
        params.help_full,
        params.show_hidden,
        tools,
    )

    // WORKFLOW: Run main workflow
    ch_nfcore_references = NFCORE_REFERENCES(ch_pipeline_initialisation.references, tools, params.skip_published ? params.outdir : null)

    // VERSIONS
    collated_versions = softwareVersionsToYAML(channel.topic('versions'))
        .collect()
        .map { items ->
            record(name: 'nf_core_references_software_mqc_versions.yml', items: items.toSorted(), newLine: true)
        }

    // MULTIQC
    multiqc_files = channel.empty()
    multiqc_report = channel.empty()

    summary_params = paramsSummaryMap(parameters_schema: "nextflow_schema.json")
    workflow_summary = record(
        name: 'workflow_summary_mqc.yaml',
        items: [paramsSummaryMultiqc(summary_params)],
    )

    multiqc_custom_methods_description = params.multiqc_methods_description ? file(params.multiqc_methods_description, checkIfExists: true) : file("${projectDir}/assets/methods_description_template.yml", checkIfExists: true)
    methods_description = record(
        name: 'methods_description_mqc.yaml',
        items: [methodsDescriptionText(multiqc_custom_methods_description)],
    )

    ch_collected_files = WRITE_FILE(channel.of(workflow_summary, methods_description).mix(collated_versions))

    multiqc_files = multiqc_files.mix(ch_collected_files)

    ch_multiqc = MULTIQC(
        multiqc_files.flatten().collect().map { files ->
            [
                [id: 'references'],
                files,
                params.multiqc_config
                    ? file(params.multiqc_config, checkIfExists: true)
                    : file("${projectDir}/assets/multiqc_config.yml", checkIfExists: true),
                params.multiqc_logo ? file(params.multiqc_logo, checkIfExists: true) : [],
                [],
                [],
            ]
        }
    )
    multiqc_report = ch_multiqc.report.map { _meta, report -> [report] }.toList()

    // SUBWORKFLOW: Run completion tasks
    PIPELINE_COMPLETION(
        params.email,
        params.email_on_fail,
        params.plaintext_email,
        params.outdir,
        params.monochrome_logs,
        ch_multiqc.report.toList(),
    )

    publish:
    multiqc                        = ch_multiqc.data.mix(ch_multiqc.plots, ch_multiqc.report)
    versions                       = ch_collected_files.filter { file -> file.name.contains('versions') }
    ascat_alleles                  = ch_nfcore_references.ascat_alleles
    ascat_loci                     = ch_nfcore_references.ascat_loci
    ascat_loci_gc                  = ch_nfcore_references.ascat_loci_gc
    ascat_loci_rt                  = ch_nfcore_references.ascat_loci_rt
    bismark_bowtie2_combined_index = ch_nfcore_references.bismark_bowtie2_combined_index.flatMap { meta, index -> bismarkIndexFiles(meta, index) }.combine(toolVersion('BISMARK_BOWTIE2_COMBINED_INDEX', 'bismark'))
    bismark_hisat2_combined_index  = ch_nfcore_references.bismark_hisat2_combined_index.flatMap { meta, index -> bismarkIndexFiles(meta, index) }.combine(toolVersion('BISMARK_HISAT2_COMBINED_INDEX', 'bismark'))
    bowtie1_index                  = ch_nfcore_references.bowtie1_index.combine(toolVersion('BOWTIE1_BUILD', 'bowtie'))
    bowtie2_index                  = ch_nfcore_references.bowtie2_index.combine(toolVersion('BOWTIE2_BUILD', 'bowtie2'))
    bwamem1_index                  = ch_nfcore_references.bwamem1_index.combine(toolVersion('BWAMEM1_INDEX', 'bwa'))
    bwamem2_index                  = ch_nfcore_references.bwamem2_index.combine(toolVersion('BWAMEM2_INDEX', 'bwamem2'))
    bwamem3meth_index              = ch_nfcore_references.bwamem3meth_index.combine(toolVersion('BWAMEM3METH_INDEX', 'bwamem3'))
    bwameth_index                  = ch_nfcore_references.bwameth_index.combine(toolVersion('BWAMETH_INDEX', 'bwameth'))
    chr_dir                        = ch_nfcore_references.chr_dir
    dragmap_hashmap                = ch_nfcore_references.dragmap_hashmap.combine(toolVersion('DRAGMAP_HASHTABLE', 'dragmap'))
    fasta                          = ch_nfcore_references.fasta
    fasta_dict                     = ch_nfcore_references.fasta_dict
    fasta_fai                      = ch_nfcore_references.fasta_fai
    fasta_sizes                    = ch_nfcore_references.fasta_sizes
    gff                            = ch_nfcore_references.gff
    gtf                            = ch_nfcore_references.gtf
    hisat2_index                   = ch_nfcore_references.hisat2_index.combine(toolVersion('HISAT2_BUILD', 'hisat2'))
    intervals_bed                  = ch_nfcore_references.intervals_bed
    kallisto_index                 = ch_nfcore_references.kallisto_index.combine(toolVersion('KALLISTO_INDEX', 'kallisto'))
    msisensorpro_list              = ch_nfcore_references.msisensorpro_list.combine(toolVersion('MSISENSORPRO_SCAN', 'msisensor-pro'))
    rsem_index                     = ch_nfcore_references.rsem_index.combine(toolVersion('RSEM_PREPAREREFERENCE_GENOME', 'rsem'))
    salmon_index                   = ch_nfcore_references.salmon_index.combine(toolVersion('SALMON_INDEX', 'salmon'))
    snapaligner_index              = ch_nfcore_references.snapaligner_index.combine(toolVersion('SNAPALIGNER_INDEX', 'snap-aligner'))
    splice_sites                   = ch_nfcore_references.splice_sites
    star_index                     = ch_nfcore_references.star_index.combine(toolVersion('STAR_GENOMEGENERATE', 'star'))
    transcript_fasta               = ch_nfcore_references.transcript_fasta
    vcf_tbi                        = ch_nfcore_references.vcf_tbi
}

output {
    multiqc {
        path "multiqc"
        overwrite 'standard'
    }
    versions {
        path "pipeline_info"
        overwrite 'standard'
    }
    ascat_alleles {
        path { meta, file ->
            file >> "${meta.species}/${meta.reference_source}/${meta.genome}/ascat/"
        }
    }
    ascat_loci {
        path { meta, file ->
            file >> "${meta.species}/${meta.reference_source}/${meta.genome}/ascat/"
        }
    }
    ascat_loci_gc {
        path { meta, file ->
            file >> "${meta.species}/${meta.reference_source}/${meta.genome}/ascat/"
        }
    }
    ascat_loci_rt {
        path { meta, file ->
            file >> "${meta.species}/${meta.reference_source}/${meta.genome}/ascat/"
        }
    }
    bismark_bowtie2_combined_index {
        path { meta, file, relative_path, version ->
            file >> "${meta.species}/${meta.reference_source}/${meta.genome}/Sequence/BismarkCombinedIndex/${version}/Bowtie2/${relative_path}"
        }
    }
    bismark_hisat2_combined_index {
        path { meta, file, relative_path, version ->
            file >> "${meta.species}/${meta.reference_source}/${meta.genome}/Sequence/BismarkCombinedIndex/${version}/Hisat2/${relative_path}"
        }
    }
    bowtie1_index {
        path { meta, file, version ->
            file >> "${meta.species}/${meta.reference_source}/${meta.genome}/Sequence/BowtieIndex/${version}"
        }
    }
    bowtie2_index {
        path { meta, file, version ->
            file >> "${meta.species}/${meta.reference_source}/${meta.genome}/Sequence/Bowtie2Index/${version}"
        }
    }
    bwamem1_index {
        path { meta, file, version ->
            file >> "${meta.species}/${meta.reference_source}/${meta.genome}/Sequence/BWAIndex/${version}"
        }
    }
    bwamem2_index {
        path { meta, file, version ->
            file >> "${meta.species}/${meta.reference_source}/${meta.genome}/Sequence/BWAmem2Index/${version}"
        }
    }
    bwamem3meth_index {
        path { meta, file, version ->
            file >> "${meta.species}/${meta.reference_source}/${meta.genome}/Sequence/BWAmem3MethIndex/${version}"
        }
    }
    bwameth_index {
        path { meta, file, version ->
            file >> "${meta.species}/${meta.reference_source}/${meta.genome}/Sequence/BwamethIndex/${version}"
        }
    }
    chr_dir {
        path { meta, file ->
            file >> "${meta.species}/${meta.reference_source}/${meta.genome}/Sequence/chr"
        }
    }
    dragmap_hashmap {
        path { meta, file, version ->
            file >> "${meta.species}/${meta.reference_source}/${meta.genome}/Sequence/dragmap/${version}"
        }
    }
    fasta {
        path { meta, file ->
            file >> "${meta.species}/${meta.reference_source}/${meta.genome}/Sequence/WholeGenomeFasta/${file.fileName}"
        }
    }
    fasta_dict {
        path { meta, file ->
            file >> "${meta.species}/${meta.reference_source}/${meta.genome}/Sequence/WholeGenomeFasta/${file.fileName}"
        }
    }
    fasta_fai {
        path { meta, file ->
            file >> "${meta.species}/${meta.reference_source}/${meta.genome}/Sequence/WholeGenomeFasta/${file.fileName}"
        }
    }
    fasta_sizes {
        path { meta, file ->
            file >> "${meta.species}/${meta.reference_source}/${meta.genome}/Sequence/WholeGenomeFasta/${file.fileName}"
        }
    }
    gtf {
        path { meta, file ->
            file >> "${meta.species}/${meta.reference_source}/${meta.genome}/Annotation/Genes/${annotationDir(meta)}${file.fileName}"
        }
    }
    gff {
        path { meta, file ->
            file >> "${meta.species}/${meta.reference_source}/${meta.genome}/Annotation/Genes/${annotationDir(meta)}${file.fileName}"
        }
    }
    hisat2_index {
        path { meta, file, version ->
            file >> "${meta.species}/${meta.reference_source}/${meta.genome}/Sequence/Hisat2Index/${annotationDir(meta)}${version}"
        }
    }
    intervals_bed {
        path { meta, file ->
            file >> "${meta.species}/${meta.reference_source}/${meta.genome}/Annotation/intervals/${file.fileName}"
        }
    }
    kallisto_index {
        path { meta, file, version ->
            file >> "${meta.species}/${meta.reference_source}/${meta.genome}/Sequence/KallistoIndex/${annotationDir(meta)}${version}/${file.fileName}"
        }
    }
    msisensorpro_list {
        path { meta, file, version ->
            file >> "${meta.species}/${meta.reference_source}/${meta.genome}/Annotation/msisensorpro/${version}/${file.fileName}"
        }
    }
    rsem_index {
        path { meta, file, version ->
            file >> "${meta.species}/${meta.reference_source}/${meta.genome}/Sequence/RSEMIndex/${annotationDir(meta)}${version}"
        }
    }
    salmon_index {
        path { meta, file, version ->
            file >> "${meta.species}/${meta.reference_source}/${meta.genome}/Sequence/SalmonIndex/${annotationDir(meta)}${version}"
        }
    }
    snapaligner_index {
        path { meta, file, version ->
            file >> "${meta.species}/${meta.reference_source}/${meta.genome}/Sequence/snap/${version}"
        }
    }
    splice_sites {
        path { meta, file ->
            file >> "${meta.species}/${meta.reference_source}/${meta.genome}/Sequence/SpliceSites/${annotationDir(meta)}${file.fileName}"
        }
    }
    star_index {
        path { meta, file, version ->
            file >> "${meta.species}/${meta.reference_source}/${meta.genome}/Sequence/STARIndex/${annotationDir(meta)}${version}"
        }
    }
    transcript_fasta {
        path { meta, file ->
            file >> "${meta.species}/${meta.reference_source}/${meta.genome}/Sequence/TranscriptFasta/${annotationDir(meta)}${file.fileName}"
        }
    }
    vcf_tbi {
        path { meta, file ->
            file >> "${meta.species}/${meta.reference_source}/${meta.genome}/Annotation/${meta.annotation_source}/${file.fileName}"
        }
    }
}

/*
~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
    FUNCTIONS
~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
*/

//
// Get workflow summary for MultiQC
//
def paramsSummaryMultiqc(summary_params) {
    def summary_section = ''
    summary_params
        .keySet()
        .each { group ->
            def group_params = summary_params.get(group)
            // This gets the parameters of that particular group
            if (group_params) {
                summary_section += "    <p style=\"font-size:110%\"><b>${group}</b></p>\n"
                summary_section += "    <dl class=\"dl-horizontal\">\n"
                group_params
                    .keySet()
                    .sort()
                    .each { param ->
                        summary_section += "        <dt>${param}</dt><dd><samp>${group_params.get(param) ?: '<span style=\"color:#999999;\">N/A</a>'}</samp></dd>\n"
                    }
                summary_section += "    </dl>\n"
            }
        }

    def yaml_file_text = "id: '${workflow.manifest.name.replace('/', '-')}-summary'\n" as String
    yaml_file_text += "description: ' - this information is collected when the pipeline is started.'\n"
    yaml_file_text += "section_name: '${workflow.manifest.name} Workflow Summary'\n"
    yaml_file_text += "section_href: 'https://github.com/${workflow.manifest.name}'\n"
    yaml_file_text += "plot_type: 'html'\n"
    yaml_file_text += "data: |\n"
    yaml_file_text += "${summary_section}"

    return yaml_file_text
}

// Version a tool reported in the versions topic, without any build suffix (0.7.19-r1273 -> 0.7.19)
def toolVersion(process, tool) {
    return channel.topic('versions')
        .filter { name, tool_, _version -> name.tokenize(':')[-1] == process && tool_ == tool }
        .map { _name, _tool, version -> version.tokenize('-')[0] }
        .first()
}

// Every file of a Bismark genome folder, with its path in the folder, except the genome_mfa.* intermediates that alignment never reads
def bismarkIndexFiles(meta, index) {
    return files("${index.toUriString()}/**").findAll { file -> !file.name.startsWith('genome_mfa.') }.collect { file -> [meta, file, index.relativize(file).toString()] }
}

// Helper function to check if a reference needs to be extracted
// Add the reference type to the meta
// Depending on the extension, return the appropriate channel
def need_extract(channel, type) {
    def with_reference = channel.map { meta, reference_ -> [meta + record(reference: type), reference_] }
    return [
        to_extract: with_reference.filter { _meta, reference_ -> reference_.toString().endsWith('.gz') || reference_.toString().endsWith('.zip') },
        not_extracted: with_reference.filter { _meta, reference_ -> !(reference_.toString().endsWith('.gz') || reference_.toString().endsWith('.zip')) },
    ]
}

// Helper function to check if a reference needs to be downloaded from ncbi
// Add the reference type to the meta
// Depending on the extension, return the appropriate channel
def need_ncbi_download(channel, type) {
    def with_reference = channel.map { meta, reference_ -> [meta + record(reference: type), reference_] }
    return [
        to_download: with_reference.filter { _meta, reference_ -> reference_.toString().contains('ncbi.nlm.nih.gov') },
        not_downloaded: with_reference.filter { _meta, reference_ -> !reference_.toString().contains('ncbi.nlm.nih.gov') },
    ]
}
