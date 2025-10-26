import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: Colors.black,
      ),
      debugShowCheckedModeBanner: false,
      home: const BasicCalculatorScreen(),
    );
  }
}

class BasicCalculatorScreen extends StatefulWidget {
  const BasicCalculatorScreen({super.key});

  @override
  State<BasicCalculatorScreen> createState() => _BasicCalculatorScreenState();
}

class _BasicCalculatorScreenState extends State<BasicCalculatorScreen> {
  // --- Variables de Estado ---
  String output = "0.0";    // Pantalla principal (grande)
  String history = "";      // ¡NUEVO! Pantalla de historial (pequeña)
  
  double num1 = 0.0;
  double num2 = 0.0;
  String operand = "";
  bool justPressedOperator = false; 

  // --- Función para formatear números (quitar ".0") ---
  String formatNumber(double n) {
    if (n == n.truncate()) {
      return n.truncate().toString(); // Muestra "8"
    } else {
      return n.toString(); // Muestra "8.5"
    }
  }

  // --- Lógica Principal ---
  buttonPressed(String buttonText) {
    setState(() {
      
      if (buttonText == "C") {
        // --- 1. Lógica para Limpiar (C) ---
        output = "0.0";
        history = ""; // Limpiamos el historial
        num1 = 0.0;
        num2 = 0.0;
        operand = "";
        justPressedOperator = false;
        
      } else if (buttonText == "+" ||
          buttonText == "-" ||
          buttonText == "/" ||
          buttonText == "x") {
        // --- 2. Lógica para Operadores (+, -, x, /) ---
        num1 = double.parse(output); 
        operand = buttonText;
        
        // ¡NUEVO! Actualizamos el historial
        history = "${formatNumber(num1)} $operand";
        
        justPressedOperator = true;
        
      } else if (buttonText == "=") {
        // --- 3. Lógica para el Igual (=) ---
        if (operand.isEmpty) return; 

        num2 = double.parse(output); 
        double result = 0.0;

        if (operand == "+") {
          result = (num1 + num2);
        } else if (operand == "-") {
          result = (num1 - num2);
        } else if (operand == "x") {
          result = (num1 * num2);
        } else if (operand == "/") {
          if (num2 == 0) {
            output = "Error";
            history = ""; // Limpia historial en error
            num1 = 0.0; num2 = 0.0; operand = "";
            justPressedOperator = true;
            return;
          }
          result = (num1 / num2);
        }

        // Mostramos la operación completa en el historial
        history = "${formatNumber(num1)} $operand ${formatNumber(num2)} =";
        
        // Mostramos el resultado en la pantalla principal
        output = formatNumber(result);
        
        // Reseteamos
        num1 = 0.0; num2 = 0.0; operand = "";
        justPressedOperator = true; 
        
      } else {
        // --- 4. Lógica para Números (0-9) ---
        
        if (justPressedOperator) {
          // Si se presionó "+", el nuevo número REEMPLAZA la pantalla
          output = buttonText;
          justPressedOperator = false;
        } else {
          // Si no, seguimos concatenando
          if (output == "0.0" || output == "0" || output == "Error") {
            output = buttonText; 
          } else {
            // Evita números demasiado largos
            if (output.length > 10) return; 
            output = output + buttonText;
          }
        }
      }
    });
  }


  // --- Widget reutilizable para construir cada botón ---
  Widget buildButton(
    String buttonText, {
    int flex = 1,
    Color buttonColor = const Color(0xFF3E3E3E),
    Color textColor = Colors.white,
  }) {
    return Expanded(
      flex: flex,
      child: Container(
        margin: const EdgeInsets.all(5.0),
        child: ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: buttonColor,
            padding: const EdgeInsets.all(22.0),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(25.0),
            ),
          ),
          onPressed: () => buttonPressed(buttonText),
          child: Text(
            buttonText,
            style: TextStyle(
              fontSize: 26.0,
              fontWeight: FontWeight.w600,
              color: textColor,
            ),
          ),
        ),
      ),
    );
  }

  // --- Método Build (El Layout) ---
  @override
  Widget build(BuildContext context) {
    const Color numColor = Color(0xFF3E3E3E);
    const Color opColor = Color(0xFF005DB9);

    Widget calculatorWidget = Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        
        // ---  PANTALLA DE HISTORIAL ---
        Container(
          alignment: Alignment.bottomRight,
          padding: const EdgeInsets.symmetric(horizontal: 12.0),
          constraints: const BoxConstraints(minHeight: 40), // Altura para el historial
          child: Text(
            history, // Muestra la variable 'history'
            style: const TextStyle(
              fontSize: 24.0, // Fuente más pequeña
              fontWeight: FontWeight.w300,
              color: Colors.white70, // Color grisáceo
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),

        // --- PANTALLA PRINCIPAL ---
        Container(
          alignment: Alignment.bottomRight,
          padding: const EdgeInsets.symmetric(
            vertical: 10.0, // Un poco menos de padding vertical
            horizontal: 12.0,
          ),
          constraints: const BoxConstraints(minHeight: 100), // Altura para el output
          child: Text(
            output, // Muestra la variable 'output'
            style: const TextStyle(
              fontSize: 64.0,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),

        // --- Cuadrícula de Botones ---
        
        Column(
          children: [
            Row(
              children: <Widget>[
                buildButton("7", buttonColor: numColor),
                buildButton("8", buttonColor: numColor),
                buildButton("9", buttonColor: numColor),
                buildButton("/", buttonColor: opColor),
              ],
            ),
            Row(
              children: <Widget>[
                buildButton("4", buttonColor: numColor),
                buildButton("5", buttonColor: numColor),
                buildButton("6", buttonColor: numColor),
                buildButton("x", buttonColor: opColor),
              ],
            ),
            Row(
              children: <Widget>[
                buildButton("1", buttonColor: numColor),
                buildButton("2", buttonColor: numColor),
                buildButton("3", buttonColor: numColor),
                buildButton("-", buttonColor: opColor),
              ],
            ),
            Row(
              children: <Widget>[
                buildButton("0", flex: 3, buttonColor: numColor),
                buildButton("+", buttonColor: opColor),
              ],
            ),
            Row(
              children: <Widget>[
                buildButton("C", buttonColor: numColor),
                buildButton("=", flex: 3, buttonColor: opColor),
              ],
            ),
          ],
        )
      ],
    );

    // --- Devolvemos el Scaffold ---
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: 400.0,
            ),
            child: Padding( 
              padding: const EdgeInsets.all(8.0),
              child: calculatorWidget,
            ),
          ),
        ),
      ),
    );
  }
}