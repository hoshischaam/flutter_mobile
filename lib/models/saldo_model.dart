class Saldo {
  final double totalSaldo;
  final int evPoin;
  final double saldoPendapatan;
  final double saldoRefund;

  Saldo({
    this.totalSaldo = 0.0,
    this.evPoin = 0,
    this.saldoPendapatan = 0.0,
    this.saldoRefund = 0.0,
  });

  Saldo copyWith({
    double? totalSaldo,
    int? evPoin,
    double? saldoPendapatan,
    double? saldoRefund,
  }) {
    return Saldo(
      totalSaldo: totalSaldo ?? this.totalSaldo,
      evPoin: evPoin ?? this.evPoin,
      saldoPendapatan: saldoPendapatan ?? this.saldoPendapatan,
      saldoRefund: saldoRefund ?? this.saldoRefund,
    );
  }
}
