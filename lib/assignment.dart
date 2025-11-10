import 'dart:math';

abstract class BankAccount {
  final String _accountNumber;
  String _holderName;
  double _balance;

  BankAccount(this._accountNumber, this._holderName, [double initialBalance = 0])
      : _balance = initialBalance;

  String get accountNumber => _accountNumber;
  String get holderName => _holderName;
  double get balance => _balance;

  set holderName(String name) {
    if (name.trim().isEmpty) throw ArgumentError('Holder name cannot be empty');
    _holderName = name;
  }

  void setBalance(double value) => _balance = value;

  void deposit(double amount);
  void withdraw(double amount);

  void displayInfo() {
    print('Account: $_accountNumber | Holder: $_holderName | Balance: \$${_balance.toStringAsFixed(2)}');
  }
}

abstract class InterestBearing {
  double calculateInterest();
}

class SavingsAccount extends BankAccount implements InterestBearing {
  static const double minBalance = 500.0;
  static const double interestRate = 0.02;
  final int withdrawalLimitPerMonth;
  int _withdrawalsThisMonth = 0;

  SavingsAccount(String accountNumber, String holderName, [double initialBalance = 0])
      : withdrawalLimitPerMonth = 3,
        super(accountNumber, holderName, initialBalance) {
    if (initialBalance < minBalance) {
      throw ArgumentError('Initial balance must be at least \$${minBalance.toStringAsFixed(2)}');
    }
  }

  @override
  void deposit(double amount) {
    if (amount <= 0) throw ArgumentError('Deposit amount must be positive');
    setBalance(balance + amount);
    print('Deposited \$${amount.toStringAsFixed(2)} to savings $accountNumber');
  }

  @override
  void withdraw(double amount) {
    if (amount <= 0) throw ArgumentError('Withdrawal amount must be positive');
    if (_withdrawalsThisMonth >= withdrawalLimitPerMonth) {
      throw StateError('Withdrawal limit reached for this month');
    }
    if (balance - amount < minBalance) {
      throw StateError('Cannot withdraw below minimum balance of \$${minBalance.toStringAsFixed(2)}');
    }
    setBalance(balance - amount);
    _withdrawalsThisMonth++;
    print('Withdrew \$${amount.toStringAsFixed(2)} from savings $accountNumber');
  }

  @override
  double calculateInterest() {
    return balance * interestRate;
  }

  void applyInterest() {
    final interest = calculateInterest();
    setBalance(balance + interest);
    print('Applied interest \$${interest.toStringAsFixed(2)} to savings $accountNumber');
  }

  void resetMonthlyCounters() {
    _withdrawalsThisMonth = 0;
  }
}

class CheckingAccount extends BankAccount {
  static const double overdraftFee = 35.0;

  CheckingAccount(super.accountNumber, super.holderName, [super.initialBalance]);

  @override
  void deposit(double amount) {
    if (amount <= 0) throw ArgumentError('Deposit amount must be positive');
    setBalance(balance + amount);
    print('Deposited \$${amount.toStringAsFixed(2)} to checking $accountNumber');
  }

  @override
  void withdraw(double amount) {
    if (amount <= 0) throw ArgumentError('Withdrawal amount must be positive');
    setBalance(balance - amount);
    print('Withdrew \$${amount.toStringAsFixed(2)} from checking $accountNumber');
    if (balance < 0) {
      setBalance(balance - overdraftFee);
      print('Overdraft! Applied fee \$${overdraftFee.toStringAsFixed(2)}');
    }
  }
}

class PremiumAccount extends BankAccount implements InterestBearing {
  static const double minBalance = 10000.0;
  static const double interestRate = 0.05;

  PremiumAccount(String accountNumber, String holderName, [double initialBalance = 0])
      : super(accountNumber, holderName, initialBalance) {
    if (initialBalance < minBalance) {
      throw ArgumentError('Initial balance must be at least \$${minBalance.toStringAsFixed(2)}');
    }
  }

  @override
  void deposit(double amount) {
    if (amount <= 0) throw ArgumentError('Deposit amount must be positive');
    setBalance(balance + amount);
    print('Deposited \$${amount.toStringAsFixed(2)} to premium $accountNumber');
  }

  @override
  void withdraw(double amount) {
    if (amount <= 0) throw ArgumentError('Withdrawal amount must be positive');
    if (balance - amount < minBalance) {
      throw StateError('Cannot withdraw below minimum balance of \$${minBalance.toStringAsFixed(2)}');
    }
    setBalance(balance - amount);
    print('Withdrew \$${amount.toStringAsFixed(2)} from premium $accountNumber');
  }

  @override
  double calculateInterest() {
    return balance * interestRate;
  }

  void applyInterest() {
    final interest = calculateInterest();
    setBalance(balance + interest);
    print('Applied interest \$${interest.toStringAsFixed(2)} to premium $accountNumber');
  }
}

class Bank {
  final Map<String, BankAccount> _accounts = {};
  final Random _rand = Random();

  String _generateAccountNumber() {
    String candidate;
    do {
      candidate = 'AC${100000 + _rand.nextInt(900000)}';
    } while (_accounts.containsKey(candidate));
    return candidate;
  }

  BankAccount createSavings(String holderName, double initialBalance) {
    final accNo = _generateAccountNumber();
    final account = SavingsAccount(accNo, holderName, initialBalance);
    _accounts[accNo] = account;
    print('Created Savings account $accNo for $holderName');
    return account;
  }

  BankAccount createChecking(String holderName, [double initialBalance = 0]) {
    final accNo = _generateAccountNumber();
    final account = CheckingAccount(accNo, holderName, initialBalance);
    _accounts[accNo] = account;
    print('Created Checking account $accNo for $holderName');
    return account;
  }

  BankAccount createPremium(String holderName, double initialBalance) {
    final accNo = _generateAccountNumber();
    final account = PremiumAccount(accNo, holderName, initialBalance);
    _accounts[accNo] = account;
    print('Created Premium account $accNo for $holderName');
    return account;
  }

  BankAccount? findAccount(String accountNumber) => _accounts[accountNumber];

  bool transfer(String fromAcc, String toAcc, double amount) {
    final src = findAccount(fromAcc);
    final dst = findAccount(toAcc);
    if (src == null || dst == null || amount <= 0) return false;
    try {
      src.withdraw(amount);
      dst.deposit(amount);
      print('Transferred \$${amount.toStringAsFixed(2)} from $fromAcc to $toAcc');
      return true;
    } catch (e) {
      print('Transfer failed: $e');
      return false;
    }
  }

  void generateReport() {
    print('--- Bank Accounts Report ---');
    for (var acc in _accounts.values) {
      acc.displayInfo();
    }
    print('--- End of Report ---');
  }

  void applyMonthlyInterest() {
    for (var acc in _accounts.values) {
      if (acc is InterestBearing) {
        if (acc is SavingsAccount) acc.applyInterest();
        if (acc is PremiumAccount) acc.applyInterest();
      }
    }
  }

  void resetMonthlyCounters() {
    for (var acc in _accounts.values) {
      if (acc is SavingsAccount) acc.resetMonthlyCounters();
    }
  }
}

void main() {
  final bank = Bank();

  final saving = bank.createSavings('Ram', 1500.0);
  final checking = bank.createChecking('Shyam', 200.0);
  final premium = bank.createPremium('Sita', 15000.0);

  print('\n--- Initial report ---');
  bank.generateReport();

  saving.deposit(200);
  checking.deposit(200);
  premium.deposit(200);

  saving.withdraw(300);
  saving.withdraw(100);
  saving.withdraw(50);

  try {
    saving.withdraw(10);
  } catch (e) {
    print('Savings error: $e');
  }

  try {
    checking.withdraw(500);
  } catch (e) {
    print('Checking error: $e');
  }

  try {
    premium.withdraw(6000);
  } catch (e) {
    print('Premium error: $e');
  }

  print('\n--- After transactions ---');
  bank.generateReport();

  bank.transfer(premium.accountNumber, checking.accountNumber, 3000);

  print('\n--- After transfer ---');
  bank.generateReport();

  bank.applyMonthlyInterest();

  print('\n--- Final report ---');
  bank.generateReport();

  bank.resetMonthlyCounters();
  print('\n--- Monthly counters reset ---');
}
