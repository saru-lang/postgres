Feature: Values

  @values/both-ways
  Scenario: Each kind of value goes to the server and comes back
    When a program sends a truth value, a number, a text, bytes or a time and asks for it again
    Then it gets the same value

  @values/no-value
  Scenario: A value that is not there is told from an empty one
    When a program asks for a value that is not there and for an empty one
    Then it can tell them apart

  @values/other-types
  Scenario: A type without a value of its own comes as text
    When a program asks for a number with a fixed number of decimals, a date or an infinite time
    Then it gets the text that the server has for it, with all digits
