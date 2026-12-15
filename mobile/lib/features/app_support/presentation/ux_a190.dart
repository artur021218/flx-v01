import 'package:flutter/material.dart';
import 'package:mobile/core/ui/fl_button.dart';

class PaymentScreen extends StatelessWidget {
  const PaymentScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            children: [
              Text('Finalizar pagamento', style: Theme.of(context).textTheme.headlineSmall),
              const SizedBox(height: 16),
              Text('Premium Anual - R\$ 39,90/mês'),
              const SizedBox(height: 32),
              RadioGroup<int>(
                groupValue: 1,
                onChanged: (v) {},
                child: const Column(
                  children: [
                    RadioListTile(value: 1, title: Text('Cartão de crédito')),
                    RadioListTile(value: 2, title: Text('Pix')),
                    RadioListTile(value: 3, title: Text('PayPal')),
                  ],
                ),
              ),
              const Spacer(),
              SizedBox(
                width: double.infinity,
                child: FLButton(
                  onPressed: () {},
                  child: const Text('PAGAR AGORA'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
