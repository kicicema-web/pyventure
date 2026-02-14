import 'package:flutter/foundation.dart';

/// Pre-compiled regex patterns — created once, reused every call.
final _assignRe = RegExp(r'^(\w+)\s*=\s*(.+)$');
final _printRe = RegExp(r'^print\((.+)\)$');
final _forRangeRe = RegExp(r'^for\s+(\w+)\s+in\s+range\((\d+)\):$');
final _forListRe = RegExp(r'^for\s+(\w+)\s+in\s+(\w+):$');
final _assignOpRe = RegExp(r'^(\w+)\s*(-=|\+=|=)\s*(.+)$');
final _defRe = RegExp(r'^def\s+(\w+)\(([^)]*)\):$');
final _typeRe = RegExp(r'^type\((.+)\)$');
final _funcCallRe = RegExp(r'^(\w+)\(([^)]*)\)$');
final _dictAccessRe = RegExp(r'^(\w+)\[(.+)\]$');
final _fStringVarRe = RegExp(r'\{([^}]+)\}');

/// Runs Python simulation off the main thread.
Future<String> simulatePythonAsync(String code) {
  return compute(_simulatePython, code);
}

String _simulatePython(String code) {
  final lines = code.split('\n');
  final output = <String>[];
  final vars = <String, dynamic>{};

  for (var i = 0; i < lines.length; i++) {
    final line = lines[i].trim();
    if (line.isEmpty || line.startsWith('#')) continue;

    final assignMatch = _assignRe.firstMatch(line);
    if (assignMatch != null && !line.startsWith('print')) {
      final name = assignMatch.group(1)!;
      final value = _evalExpression(assignMatch.group(2)!, vars);
      vars[name] = value;
      continue;
    }

    final printMatch = _printRe.firstMatch(line);
    if (printMatch != null) {
      final arg = printMatch.group(1)!.trim();
      final result = _evalExpression(arg, vars);
      output.add(result.toString());
      continue;
    }

    final forMatch = _forRangeRe.firstMatch(line);
    if (forMatch != null) {
      final varName = forMatch.group(1)!;
      final count = int.parse(forMatch.group(2)!);
      final body = _collectBody(lines, i);
      for (var j = 0; j < count; j++) {
        vars[varName] = j;
        _execBody(body, vars, output);
      }
      continue;
    }

    final forListMatch = _forListRe.firstMatch(line);
    if (forListMatch != null) {
      final varName = forListMatch.group(1)!;
      final listName = forListMatch.group(2)!;
      final list = vars[listName];
      if (list is List) {
        final body = _collectBody(lines, i);
        for (final item in list) {
          vars[varName] = item;
          _execBody(body, vars, output);
        }
      }
      continue;
    }

    if (line.startsWith('while ') && line.endsWith(':')) {
      final condStr = line.substring(6, line.length - 1).trim();
      final body = _collectBody(lines, i);
      var safety = 0;
      while (_evalCondition(condStr, vars) && safety < 1000) {
        safety++;
        for (final bodyLine in body) {
          final bAssign = _assignOpRe.firstMatch(bodyLine);
          if (bAssign != null && !bodyLine.startsWith('print')) {
            final vn = bAssign.group(1)!;
            final op = bAssign.group(2)!;
            final val = _evalExpression(bAssign.group(3)!, vars);
            if (op == '-=' && vars[vn] is int && val is int) {
              vars[vn] = (vars[vn] as int) - val;
            } else if (op == '+=' && vars[vn] is int && val is int) {
              vars[vn] = (vars[vn] as int) + val;
            } else {
              vars[vn] = val;
            }
            continue;
          }
          final bPrintMatch = _printRe.firstMatch(bodyLine);
          if (bPrintMatch != null) {
            output.add(_evalExpression(bPrintMatch.group(1)!, vars).toString());
          }
        }
      }
      continue;
    }

    if (line.startsWith('if ') && line.endsWith(':')) {
      _handleIf(lines, i, vars, output);
      continue;
    }

    if (line.startsWith('def ') && line.endsWith(':')) {
      final defMatch = _defRe.firstMatch(line);
      if (defMatch != null) {
        final funcName = defMatch.group(1)!;
        final params = defMatch.group(2)!;
        final body = _collectBody(lines, i);
        vars['__func_$funcName'] = {'params': params, 'body': body};
      }
      continue;
    }
  }

  return output.join('\n');
}

/// Collects indented body lines after a block statement at [blockIdx].
List<String> _collectBody(List<String> lines, int blockIdx) {
  final body = <String>[];
  for (var j = blockIdx + 1; j < lines.length; j++) {
    if (lines[j].startsWith('    ') || lines[j].startsWith('\t')) {
      body.add(lines[j].trim());
    } else {
      break;
    }
  }
  return body;
}

/// Execute body lines (print only).
void _execBody(List<String> body, Map<String, dynamic> vars, List<String> output) {
  for (final bodyLine in body) {
    final bPrintMatch = _printRe.firstMatch(bodyLine);
    if (bPrintMatch != null) {
      output.add(_evalExpression(bPrintMatch.group(1)!, vars).toString());
    }
  }
}

void _handleIf(List<String> lines, int lineIdx, Map<String, dynamic> vars, List<String> output) {
  final line = lines[lineIdx].trim();
  final condStr = line.substring(3, line.length - 1).trim();
  final result = _evalCondition(condStr, vars);

  var i = lineIdx + 1;
  final body = <String>[];
  while (i < lines.length && (lines[i].startsWith('    ') || lines[i].startsWith('\t'))) {
    body.add(lines[i].trim());
    i++;
  }

  if (result) {
    _execBody(body, vars, output);
  } else {
    while (i < lines.length) {
      final nextLine = lines[i].trim();
      if (nextLine.startsWith('elif ') && nextLine.endsWith(':')) {
        final elifCond = nextLine.substring(5, nextLine.length - 1).trim();
        i++;
        final elifBody = <String>[];
        while (i < lines.length && (lines[i].startsWith('    ') || lines[i].startsWith('\t'))) {
          elifBody.add(lines[i].trim());
          i++;
        }
        if (_evalCondition(elifCond, vars)) {
          _execBody(elifBody, vars, output);
          break;
        }
      } else if (nextLine == 'else:') {
        i++;
        final elseBody = <String>[];
        while (i < lines.length && (lines[i].startsWith('    ') || lines[i].startsWith('\t'))) {
          elseBody.add(lines[i].trim());
          i++;
        }
        _execBody(elseBody, vars, output);
        break;
      } else {
        break;
      }
    }
  }
}

dynamic _evalExpression(String expr, Map<String, dynamic> vars) {
  expr = expr.trim();

  if ((expr.startsWith('"') && expr.endsWith('"')) ||
      (expr.startsWith("'") && expr.endsWith("'"))) {
    return expr.substring(1, expr.length - 1);
  }

  if (expr.startsWith('f"') && expr.endsWith('"')) {
    var s = expr.substring(2, expr.length - 1);
    s = s.replaceAllMapped(_fStringVarRe, (m) {
      return _evalExpression(m.group(1)!, vars).toString();
    });
    return s;
  }

  if (expr.startsWith('[') && expr.endsWith(']')) {
    final inner = expr.substring(1, expr.length - 1);
    return inner.split(',').map((e) => _evalExpression(e.trim(), vars)).toList();
  }

  if (expr.startsWith('{') && expr.endsWith('}')) {
    final inner = expr.substring(1, expr.length - 1);
    final map = <String, dynamic>{};
    for (final pair in inner.split(',')) {
      final kv = pair.split(':');
      if (kv.length == 2) {
        final k = _evalExpression(kv[0].trim(), vars).toString();
        map[k] = _evalExpression(kv[1].trim(), vars);
      }
    }
    return map;
  }

  final typeMatch = _typeRe.firstMatch(expr);
  if (typeMatch != null) {
    final val = _evalExpression(typeMatch.group(1)!, vars);
    if (val is int) return "<class 'int'>";
    if (val is double) return "<class 'float'>";
    if (val is String) return "<class 'str'>";
    if (val is bool) return "<class 'bool'>";
    return "<class 'object'>";
  }

  final funcCallMatch = _funcCallRe.firstMatch(expr);
  if (funcCallMatch != null) {
    final funcName = funcCallMatch.group(1)!;
    final argsStr = funcCallMatch.group(2)!;
    final funcDef = vars['__func_$funcName'];
    if (funcDef != null) {
      final paramDefs = (funcDef['params'] as String).split(',');
      final args = argsStr.isEmpty ? <String>[] : argsStr.split(',');
      final localVars = Map<String, dynamic>.from(vars);
      for (var i = 0; i < paramDefs.length; i++) {
        final param = paramDefs[i].trim();
        if (param.contains('=')) {
          final parts = param.split('=');
          final pName = parts[0].trim();
          final defaultVal = _evalExpression(parts[1].trim(), vars);
          localVars[pName] =
              i < args.length ? _evalExpression(args[i].trim(), vars) : defaultVal;
        } else if (i < args.length) {
          localVars[param] = _evalExpression(args[i].trim(), vars);
        }
      }
      for (final bodyLine in funcDef['body'] as List<String>) {
        if (bodyLine.startsWith('return ')) {
          return _evalExpression(bodyLine.substring(7), localVars);
        }
      }
    }
  }

  final dictAccessMatch = _dictAccessRe.firstMatch(expr);
  if (dictAccessMatch != null) {
    final vName = dictAccessMatch.group(1)!;
    final key = _evalExpression(dictAccessMatch.group(2)!, vars);
    final dict = vars[vName];
    if (dict is Map) return dict[key.toString()];
    if (dict is List && key is int) return dict[key];
  }

  final intVal = int.tryParse(expr);
  if (intVal != null) return intVal;
  final doubleVal = double.tryParse(expr);
  if (doubleVal != null) return doubleVal;
  if (expr == 'True') return true;
  if (expr == 'False') return false;

  if (expr.contains('**')) {
    final parts = expr.split('**');
    if (parts.length == 2) {
      final l = _evalExpression(parts[0], vars);
      final r = _evalExpression(parts[1], vars);
      if (l is num && r is num) {
        var result = 1;
        for (var i = 0; i < r.toInt(); i++) {
          result *= l.toInt();
        }
        return result;
      }
    }
  }

  if (expr.contains('*') && !expr.contains('**')) {
    final parts = expr.split('*');
    if (parts.length == 2) {
      final l = _evalExpression(parts[0], vars);
      final r = _evalExpression(parts[1], vars);
      if (l is int && r is int) return l * r;
      if (l is num && r is num) return l * r;
      if (l is String && r is int) return l * r;
    }
  }

  if (expr.contains('+')) {
    final idx = expr.lastIndexOf('+');
    final l = _evalExpression(expr.substring(0, idx), vars);
    final r = _evalExpression(expr.substring(idx + 1), vars);
    if (l is int && r is int) return l + r;
    if (l is num && r is num) return l + r;
    if (l is String && r is String) return l + r;
  }

  if (expr.contains('-') && !expr.startsWith('-')) {
    final idx = expr.lastIndexOf('-');
    if (idx > 0) {
      final l = _evalExpression(expr.substring(0, idx), vars);
      final r = _evalExpression(expr.substring(idx + 1), vars);
      if (l is int && r is int) return l - r;
      if (l is num && r is num) return l - r;
    }
  }

  if (vars.containsKey(expr)) return vars[expr];
  return expr;
}

bool _evalCondition(String cond, Map<String, dynamic> vars) {
  if (cond.contains(' and ')) {
    return cond.split(' and ').every((p) => _evalCondition(p.trim(), vars));
  }
  if (cond.contains(' or ')) {
    return cond.split(' or ').any((p) => _evalCondition(p.trim(), vars));
  }
  if (cond.startsWith('not ')) {
    return !_evalCondition(cond.substring(4).trim(), vars);
  }

  for (final op in ['>=', '<=', '!=', '==', '>', '<']) {
    if (cond.contains(op)) {
      final parts = cond.split(op);
      if (parts.length == 2) {
        final l = _evalExpression(parts[0].trim(), vars);
        final r = _evalExpression(parts[1].trim(), vars);
        switch (op) {
          case '==':
            return l == r;
          case '!=':
            return l != r;
          case '>':
            return (l as num) > (r as num);
          case '<':
            return (l as num) < (r as num);
          case '>=':
            return (l as num) >= (r as num);
          case '<=':
            return (l as num) <= (r as num);
        }
      }
    }
  }

  final val = _evalExpression(cond, vars);
  if (val is bool) return val;
  if (val is int) return val != 0;
  return val != null;
}
