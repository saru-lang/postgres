Feature: Transactions

  @transactions/levels
  Scenario: A transaction has the level that was asked for
    When a program begins a transaction with a level, which may be for reading only
    Then the server uses this level
    And it refuses changes if the transaction is for reading only

  @transactions/kept
  Scenario: What is committed stays and the rest is undone
    When a program commits one transaction, undoes another and gives a session up in a third
    Then only the changes of the first are there

  @transactions/failed
  Scenario: A transaction that failed cannot be committed
    Given a transaction in which a command has failed
    When a program commits it
    Then the commit fails

  @transactions/refused
  Scenario: A refused commit leaves the connection good
    Given a transaction that breaks a constraint which the server checks at its end
    When a program commits it
    Then it learns the code and the text of the server
    And the pool keeps the connection
