/**
 * @name Untrusted input reaches interpolating StringSubstitutor
 * @description Command line input flows into replace() of a StringSubstitutor created by createInterpolator().
 * @kind path-problem
 * @problem.severity error
 * @id study/text4shell
 */

import java
import semmle.code.java.dataflow.DataFlow
import semmle.code.java.dataflow.TaintTracking

class InterpolatorCreation extends MethodCall {
  InterpolatorCreation() {
    this.getMethod().hasName("createInterpolator") and
    this.getMethod().getDeclaringType().hasQualifiedName("org.apache.commons.text", "StringSubstitutor")
  }
}

class InterpolatingReplace extends MethodCall {
  InterpolatingReplace() {
    this.getMethod().hasName("replace") and
    this.getMethod().getDeclaringType().hasQualifiedName("org.apache.commons.text", "StringSubstitutor") and
    exists(InterpolatorCreation c |
      DataFlow::localFlow(DataFlow::exprNode(c), DataFlow::exprNode(this.getQualifier()))
    )
  }
}

module Text4ShellConfig implements DataFlow::ConfigSig {
  predicate isSource(DataFlow::Node n) {
    exists(MainMethod m | n.asParameter() = m.getParameter(0))
  }

  predicate isSink(DataFlow::Node n) {
    exists(InterpolatingReplace r | n.asExpr() = r.getArgument(0))
  }
}

module Text4ShellFlow = TaintTracking::Global<Text4ShellConfig>;

import Text4ShellFlow::PathGraph

from Text4ShellFlow::PathNode source, Text4ShellFlow::PathNode sink
where Text4ShellFlow::flowPath(source, sink)
select sink.getNode(), source, sink, "Untrusted input reaches an interpolating StringSubstitutor."
