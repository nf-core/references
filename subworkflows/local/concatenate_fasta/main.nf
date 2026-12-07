include { FIND_CONCATENATE } from '../../../modules/nf-core/find/concatenate'
include { GUNZIP           } from '../../../modules/nf-core/gunzip'

workflow CONCATENATE_FASTA {
    take:
    fasta_parts // channel: [meta, *.f(ast|n)?a(.gz)], one per file of a fasta list, meta.fasta_parts files per genome

    main:
    to_gunzip = fasta_parts.branch { _meta, fasta_ ->
        gz: fasta_.name.endsWith('.gz')
        plain: true
    }

    // Group the files of each genome as soon as all of them are ready
    parts = to_gunzip.plain
        .mix(GUNZIP(to_gunzip.gz).gunzip)
        .map { meta, fasta_ -> [groupKey(meta, meta.fasta_parts), fasta_] }
        .groupTuple()
        .map { key, fasta_ -> [key.getGroupTarget(), fasta_] }

    FIND_CONCATENATE(parts)

    emit:
    fasta = FIND_CONCATENATE.out.file_out // channel: [meta, <genome>.fasta]
}
