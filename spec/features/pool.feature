Feature: A pool

  @pool/shared
  Scenario: Many coroutines share a few connections
    When many coroutines run commands over a pool of a few connections
    Then each command runs once
    And there are never more connections than the pool may have

  @pool/ended
  Scenario: A connection that the server has ended is not given out
    Given a pool with a connection that the server has ended while nobody used it
    When a program runs a command
    Then the command runs over a new connection

  @pool/busy
  Scenario: Nobody waits for a free connection longer than the pool says
    Given a pool whose only connection is in use
    When a program runs a command
    Then it learns after the wait of the pool that no connection is free
    And an answer may take longer than this wait

  @pool/goodbye
  Scenario: A pool that is given up ends its connections
    When a program gives a pool up
    Then the server is told that its connections end
