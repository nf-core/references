# nf-core/references: Changelog

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/)
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## dev

### Added

- [#72](https://github.com/nf-core/references/pull/72) - Compress vcf files when they are not already compressed
- [#74](https://github.com/nf-core/references/pull/74) - Add DOI
- [#76](https://github.com/nf-core/references/pull/76) - Add untar and unzip
- [#89](https://github.com/nf-core/references/pull/89) - Added EDAM for bwa/index and bwamem2/index
- [#90](https://github.com/nf-core/references/pull/90) - Added link to Bluesky
- [#92](https://github.com/nf-core/references/pull/92) - Added tests for prepare_genome_dnaseq and prepare_genome_rnaseq
- [#118](https://github.com/nf-core/references/pull/118) - Added metro map
- [#119](https://github.com/nf-core/references/pull/119) - Added logo
- [#139](https://github.com/nf-core/references/pull/139) - Added NCBI_API_KEY support to avoid rate limiting on NCBI Datasets API
- [#140](https://github.com/nf-core/references/pull/140) - Added `tools_bundle` and `skip_tools` parameters for pre-defined tool bundles (`all`, `rnaseq`, `sarek`)
- [#142](https://github.com/nf-core/references/pull/142) - Add `AGENTS.md` file with nf-core agent instructions
- [#145](https://github.com/nf-core/references/pull/145) - Added NCBI_API_KEY to env scope in nextflow.config
- [#152](https://github.com/nf-core/references/pull/152) - Add `manifest.diagram` to `nextflow.config`
- [#154](https://github.com/nf-core/references/pull/154) - Added `--hisat2_skip_splice_sites` parameter to skip splice site extraction for prokaryotic genomes
- [#155](https://github.com/nf-core/references/pull/155) - Added species-specific STAR index parameters (`--star_sjdbOverhang`, `--star_genomeSAindexNbases`) with per-genome asset file configuration
- [#159](https://github.com/nf-core/references/pull/159) - Add release roadmap for rnaseq and sarek consumability
- [#160](https://github.com/nf-core/references/pull/160) - Support list-valued VCF fields in datasheets, with positional TBI pairing (null entries trigger index building) and missing `ascat_loci_rt` schema entry
- [#161](https://github.com/nf-core/references/pull/161) - Add `errorMessage` validation messages to `nextflow_schema.json` parameters
- [#173](https://github.com/nf-core/references/pull/173) - Add `bwamem3meth` tool (bwa-mem3 `--meth` index) and a `methylseq` tool bundle
- [#174](https://github.com/nf-core/references/pull/174) - Add `bismark_bowtie2_combined` and `bismark_hisat2_combined` tools to the `methylseq` bundle
- [#177](https://github.com/nf-core/references/pull/177) - Support a list of files in the datasheet `fasta` field, concatenated into one fasta (e.g. a genome with spike-in controls)
- [#184](https://github.com/nf-core/references/pull/184) - Add `bwameth` tool (bwa-meth index) to the `methylseq` bundle
- [#186](https://github.com/nf-core/references/pull/186) - Add `--skip_published` and `--overwrite_published` to skip or keep already published references

### Changed

- [#73](https://github.com/nf-core/references/pull/73) - Update modules
- [#74](https://github.com/nf-core/references/pull/74) - Back to dev
- [#75](https://github.com/nf-core/references/pull/75) - Template update for nf-core/tools v3.1.1
- [#78](https://github.com/nf-core/references/pull/78) - Rename input to asset
- [#79](https://github.com/nf-core/references/pull/79) - Improve VCF handling and refactor schema for VCFs
- [#80](https://github.com/nf-core/references/pull/80) - Improve VCF publishing in index
- [#86](https://github.com/nf-core/references/pull/86) - Template update for nf-core/tools v3.2.0
- [#87](https://github.com/nf-core/references/pull/87) - Automatic nf-test sharding
- [#88](https://github.com/nf-core/references/pull/88) - Update all modules
- [#91](https://github.com/nf-core/references/pull/91) - Refactor and simplify GUNZIP, UNTAR and UNZIP usage
- [#91](https://github.com/nf-core/references/pull/91) - Split up references generation into separate subworkflows based on dnaseq or rnaseq
- [#92](https://github.com/nf-core/references/pull/92) - Improve prepare_genome_dnaseq and prepare_genome_rnaseq usage
- [#93](https://github.com/nf-core/references/pull/93) - Only one meta for all references that belongs to the same genome
- [#96](https://github.com/nf-core/references/pull/96) - Update all modules
- [#96](https://github.com/nf-core/references/pull/96) - Use nf-core version of `ARCHIVE_EXTRACT`
- [#109](https://github.com/nf-core/references/pull/109) - Improve CI (early failure + [RunsOn](https://runs-on.com/))
- [#110](https://github.com/nf-core/references/pull/110) - POC for official prepare_genome_dnaseq and prepare_genome_rnaseq subworkflows
- [#111](https://github.com/nf-core/references/pull/111) - Fix schema
- [#121](https://github.com/nf-core/references/pull/121) - Template update for nf-core/tools v3.3.2
- [#121](https://github.com/nf-core/references/pull/121) - Switch to workflow output syntax v3 (thanks to @nvnieuwk)
- [#123](https://github.com/nf-core/references/pull/123) - Prepare release 0.2
- [#131](https://github.com/nf-core/references/pull/131) - Template update for nf-core/tools v3.5.1
- [#132](https://github.com/nf-core/references/pull/132) - Update nf-core-utils plugin and use updated functions for topics
- [#137](https://github.com/nf-core/references/pull/137) - Replace local TABIX modules with nf-core `htslib/bgziptabix`
- [#138](https://github.com/nf-core/references/pull/138) - Use nf-core modules for all modules
- [#139](https://github.com/nf-core/references/pull/139) - Replace `ext.when` in config with `filter` operator in subworkflows and centralise module configs
- [#143](https://github.com/nf-core/references/pull/143) - Template update for nf-core/tools v4.0.3
- [#143](https://github.com/nf-core/references/pull/143) - Update modules
- [#146](https://github.com/nf-core/references/pull/146) - Convert meta maps to Nextflow record types
- [#147](https://github.com/nf-core/references/pull/147) - Template update for nf-core/tools v4.1.0
- [#150](https://github.com/nf-core/references/pull/150) - Replace `branch` with `filter` + `map` in datasheet_to_channel
- [#151](https://github.com/nf-core/references/pull/151) - Enable static typing and replace `collectFile` with `WRITE_FILE`
- [#153](https://github.com/nf-core/references/pull/153) - Update modules
- [#156](https://github.com/nf-core/references/pull/156) - Replace legacy `groupTuple` and `transpose` operators with `groupBy` and `flatMap`
- [#157](https://github.com/nf-core/references/pull/157) - Replace `.out` channel access with typed workflow return assignment
- [#161](https://github.com/nf-core/references/pull/161) - Document `references_base_path` description and igenomes prefix-rewriting behaviour
- [#161](https://github.com/nf-core/references/pull/161) - Replace placeholder `TODO` error messages in `schema_references.json`
- [#162](https://github.com/nf-core/references/pull/162) - Merge `prepare_genome_dnaseq` and `prepare_genome_rnaseq` into a single `prepare_genome` subworkflow
- [#162](https://github.com/nf-core/references/pull/162) - Resolve datasheet `splice_sites` paths to files so publishing works on Nextflow 26.10
- [#163](https://github.com/nf-core/references/pull/163) - Update nf-schema to 3.0.0 and migrate `paramsHelp`, `paramsSummaryLog`, and `paramsSummaryMap` to their single-options-map signatures
- [#164](https://github.com/nf-core/references/pull/164) - Replace `update_references_file` string rewriting with nf-schema `allowParamsSubstitution`, so datasheets can carry `${params.references_base_path}` placeholders
- [#165](https://github.com/nf-core/references/pull/165) - Document `--references_base_path`, multiple genomes, and the asset file format in `docs/usage.md`
- [#166](https://github.com/nf-core/references/pull/166) - Rename the datasheet `source`, `source_version`, and derived `source_vcf` meta fields to `reference_source`, `annotation_version`, and `annotation_source` (#65)
- [#168](https://github.com/nf-core/references/pull/168) - Template update for nf-core/tools v4.2.1
- [#172](https://github.com/nf-core/references/pull/172) - Template update for nf-core/tools v4.2.2
- [#175](https://github.com/nf-core/references/pull/175) - Update nft-utils to 2.0.0 and replace `getAllFilesFromDir()` with `getAllFilesFromPath()`
- [#176](https://github.com/nf-core/references/pull/176) - Update all modules and drop the `gffread` and `htslib/bgziptabix` patches
- [#182](https://github.com/nf-core/references/pull/182) - Version published folders with the tool and annotation versions
- [#187](https://github.com/nf-core/references/pull/187) - `--tools_bundle`, `--tools` and `--skip_tools` are now case-insensitive
- [#187](https://github.com/nf-core/references/pull/187) - Bump nft-utils to 2.0.1

### Removed

- [#146](https://github.com/nf-core/references/pull/146) - Removed `index.json` output in favor of Nextflow lineage tracking
- [#162](https://github.com/nf-core/references/pull/162) - Removed the separate `prepare_genome_dnaseq` and `prepare_genome_rnaseq` subworkflows in favour of `prepare_genome`
- [#180](https://github.com/nf-core/references/pull/180) - Removed the `all` tool bundle

### Fixed

- [#77](https://github.com/nf-core/references/pull/77) - Fix createsequencedictionary usage
- [#81](https://github.com/nf-core/references/pull/81) - Fix fasta_fai unnecessary regeneration
- [#90](https://github.com/nf-core/references/pull/90) - Fixed link to GHA CI broken by [87](https://github.com/nf-core/references/pull/87)
- [#141](https://github.com/nf-core/references/pull/141) - Fix snapaligner index generation when no alt liftover file is provided
- [#149](https://github.com/nf-core/references/pull/149) - Fix params access
- [#161](https://github.com/nf-core/references/pull/161) - Fix `input` mimetype from `text/csv` to `text/yaml`
- [#177](https://github.com/nf-core/references/pull/177) - Reject empty `fasta` and `vcf_*_vcf` lists in datasheets, which skipped the entry without an error
- [#178](https://github.com/nf-core/references/pull/178) - Request 1 GB for `WRITE_FILE`, which runs in the head job and failed there with the 6 GB default
- [#179](https://github.com/nf-core/references/pull/179) - Fix `bwamem3meth` output check and Bismark index publishing on S3
- [#181](https://github.com/nf-core/references/pull/181) - Fix Bismark index FASTA published as a link on S3
- [#182](https://github.com/nf-core/references/pull/182) - Report bwa-mem2 2.3 and RSEM 1.3.3 versions
- [#182](https://github.com/nf-core/references/pull/182) - Record Bismark index paths as strings in lineage
- [#183](https://github.com/nf-core/references/pull/183) - Accept HISAT2 index folders and add `snapaligner_index` to the datasheet schema
- [#183](https://github.com/nf-core/references/pull/183) - Stop publishing the input FASTA inside the RSEM index

### Dependencies

| modules           | old version | new version |
| ----------------- | ----------- | ----------- |
| bbmap             | 39.10       |             |
| bowtie            |             |             |
| --htslib          | 1.20        | 1.21        |
| --samtools        |             | 1.21        |
| bowtie2           | 2.5.2       | 2.5.4       |
| --htslib          |             | 1.21        |
| --samtools        |             | 1.21        |
| --pigz            |             | 2.8         |
| bwa               | 0.7.18      | 0.7.19      |
| --htslib          | 1.21        | 1.22.1      |
| --samtools        | 1.21        | 1.22.1      |
| bwamem2           | 2.2.1       | 2.3         |
| --htslib          |             | 1.22.1      |
| --samtools        |             | 1.22.1      |
| bwamem3           |             | 0.18.0      |
| dragmap           | 1.3.0       | 1.2.1       |
| kallisto          | 0.51.1      | 0.52.0      |
| gatk4             | 4.6.1.0     | 4.7.0.0     |
| gawk              | 5.3.0       | 5.3.1       |
| hisat2            | 2.2.1       | 2.2.3       |
| --samtools        |             | 1.24        |
| htslib/bgziptabix | 1.23.1      | 1.24        |
| multiqc           | 1.25.1      | 1.35        |
| msisensorpro/scan | 1.2.0       | 1.3.0       |
| samtools          | 1.21        | 1.24        |
| --htslib          | 1.21        | 1.24        |
| salmon            | 1.10.3      | 2.7.0       |
| snapaligner       |             | 2.0.5       |
| star              |             |             |
| --htslib          | 1.20        | 1.21        |
| --samtools        | 1.20        | 1.21        |
| untar             |             | 1.34        |
| unzip             |             | 16.02       |

> NB: Dependency has been updated if both old and new version information is present.
> NB: Dependency has been added if just the new version information is present.
> NB: Dependency has been removed if new version information isn't present.

### Subworkflows

### Deprecated

## [0.1](https://github.com/nf-core/references/releases/tag/0.1) - Tar Tarasque

Initial pre-release of nf-core/references, created with the [nf-core](https://nf-co.re/) template.
Tar is a dark grey color ( #383838), and the Tarasque is a legendary dragon from the South of France.

### Added

- [#5](https://github.com/nf-core/references/pull/5) - Brainstorm about input
- [#14](https://github.com/nf-core/references/pull/14) - nf-core/rnaseq references
- [#17](https://github.com/nf-core/references/pull/17) - nf-core/sarek references
- [#22](https://github.com/nf-core/references/pull/22) - Test pipeline output with nf-test for sarek
- [#23](https://github.com/nf-core/references/pull/23) - Tools selection
- [#24](https://github.com/nf-core/references/pull/24) - Test pipeline output with nf-test for rnaseq
- [#27](https://github.com/nf-core/references/pull/27) - Add faidx, gffread, sizes generation
- [#28](https://github.com/nf-core/references/pull/28) - Add hisat2 generation
- [#29](https://github.com/nf-core/references/pull/29) - Add hisat2_extract_sites generation
- [#31](https://github.com/nf-core/references/pull/31) - Add rsem, rsem_make_transcript_fasta generation
- [#32](https://github.com/nf-core/references/pull/32) - Add kallisto, salmon generation
- [#37](https://github.com/nf-core/references/pull/37) - Add tabix tbi generation
- [#42](https://github.com/nf-core/references/pull/42) - Add multiple references build tests
- [#43](https://github.com/nf-core/references/pull/43) - Add support for multiple known_indels_vcf via s3 globs
- [#47](https://github.com/nf-core/references/pull/47) - Add fasta assets for files in igenomes
- [#51](https://github.com/nf-core/references/pull/51) - Add fasta_fai assets for files in igenomes
- [#52](https://github.com/nf-core/references/pull/52) - Add abundantsequences_fasta, bismark_index, bowtie1_index, bowtie2_index, bwamem1_index, bwamem2_index, chrom_info, chromosomes_fasta, dragmap_hashtable, fasta_dict, genes_bed, genes_refflat, genes_refgene, genome_size_xml, gtf, hairpin_fasta, mature_fasta, readme, source, source_vcf, species, star_index and vcf assets for files in igenomes
- [#56](https://github.com/nf-core/references/pull/56) - Add fields for bowtie1_index, bowtie2_index, bwamem1_index, bwamem2_index, dragmap_hashtable, hisat2_index, kallisto_index, msisensorpro_list, rsem_index, salmon_index, star_index, vcf_tbi in assets
- [#56](https://github.com/nf-core/references/pull/56) - Add new params: kallisto_make_unique to use the --make-unique option for kallisto
- [#56](https://github.com/nf-core/references/pull/56) - New file assets/genomes/Caenorhabditis_elegans/NCBI/WBcel235_updated.yml, build from assets/genomes/Caenorhabditis_elegans/NCBI/WBcel235.yml
- [#62](https://github.com/nf-core/references/pull/62) - Added comments to the code
- [#66](https://github.com/nf-core/references/pull/66) - Output index

### Changed

- [#21](https://github.com/nf-core/references/pull/21) - Template update for nf-core/tools v3.0.2
- [#23](https://github.com/nf-core/references/pull/23) - Merge all scripts into one
- [#31](https://github.com/nf-core/references/pull/31) - Test refactor: hisat2 and rsem have their own tests
- [#33](https://github.com/nf-core/references/pull/33) - default.yml asset file is now in the test-dataset repo
- [#35](https://github.com/nf-core/references/pull/35) - Use new output system
- [#35](https://github.com/nf-core/references/pull/35) - Samtools + intervals are separate from Sarek tests now
- [#35](https://github.com/nf-core/references/pull/35) - Rename bed_intervals to intervals_bed
- [#35](https://github.com/nf-core/references/pull/35) - Rename rnaseq tests to tools tests
- [#41](https://github.com/nf-core/references/pull/41) - Better sarek tests
- [#41](https://github.com/nf-core/references/pull/41) - Better publishing for sarek related files
- [#43](https://github.com/nf-core/references/pull/43) - Fasta is no longer a required asset
- [#48](https://github.com/nf-core/references/pull/48) - Simplify VCF tabix index generation and related assets
- [#48](https://github.com/nf-core/references/pull/48) - Code refactoring (new subworfklows for each type of operations)
- [#49](https://github.com/nf-core/references/pull/49) - Better publishing for all files
- [#53](https://github.com/nf-core/references/pull/53) - Better publishing for all aligner indexes
- [#56](https://github.com/nf-core/references/pull/56) - reference_version -> source_version
- [#59](https://github.com/nf-core/references/pull/59) - Simplify input structure
- [#60](https://github.com/nf-core/references/pull/60) - Just 2 shards in CI instead of 5
- [#61](https://github.com/nf-core/references/pull/61) - Move assets in nf-core/references-assets
- [#62](https://github.com/nf-core/references/pull/62) - samplesheet -> asset
- [#62](https://github.com/nf-core/references/pull/62) - Refactor and simplify codebase
- [#63](https://github.com/nf-core/references/pull/63) - Unpack gff even when gtf is present
- [#64](https://github.com/nf-core/references/pull/64) - Improve documentation
- [#68](https://github.com/nf-core/references/pull/68) - Minor refactoring
- [#69](https://github.com/nf-core/references/pull/69) - Better comments
- [#70](https://github.com/nf-core/references/pull/70) - Prepare release 0.1

### Fixed

- [#19](https://github.com/nf-core/references/pull/19) - Use nf-core TEMPLATE
- [#23](https://github.com/nf-core/references/pull/23) - No generation of bowtie2 index for sarek
- [#30](https://github.com/nf-core/references/pull/30) - Deal with existing splice_sites
- [#33](https://github.com/nf-core/references/pull/33) - Deal with existing faidx, sizes
- [#36](https://github.com/nf-core/references/pull/36) - Deal intervals generation
- [#39](https://github.com/nf-core/references/pull/39) - Fix gtf generation and dependencies
- [#50](https://github.com/nf-core/references/pull/50) - Minimal JAVA is 17
- [#51](https://github.com/nf-core/references/pull/51) - Fix missing fasta assets for GATK build
- [#56](https://github.com/nf-core/references/pull/56) - Add new logic for skip creation of existing assets
- [#62](https://github.com/nf-core/references/pull/62) - Remove failure when no tools are specified, because one might just want to unpack assets

### Dependencies

### Subworkflows

| old name                    | new name                         |
| --------------------------- | -------------------------------- |
| SAMPLESHEET_TO_CHANNEL      | ASSET_TO_CHANNEL                 |
| CREATE_ALIGN_INDEX_WITH_GFF | CREATE_FROM_FASTA_AND_ANNOTATION |
| CREATE_ALIGN_INDEX          | CREATE_FROM_FASTA_ONLY           |
| INDEX_FASTA                 | CREATE_FROM_FASTA_ONLY           |
| UNCOMPRESS_REFERENCES       | UNCOMPRESS_ASSET                 |

> NB: Subworkflow has been updated if both old and new name is present.
> NB: Subworkflow has been added if just the new name is present.
> NB: Subworkflow has been removed if new name isn't present.
> NB: Subworkflows have been merged if several subworkflows have the same new name.

### Deprecated
