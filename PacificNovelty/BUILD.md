# Build

Quartus Prime 17.0. Open `source/pacnov.qpf` and compile, then convert the `.sof` to `.rbf` with `quartus_cpf -c`.
Reverse the bit order of each byte of `pacnov.rbf` to make `bitstream.rbf_r`.
