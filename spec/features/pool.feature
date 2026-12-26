Feature: A pool

  @pool/shared
  Scenario: Many coroutines share a few connections
    When many coroutines run commands over a pool of a few connections
    Then each command runs once
    And there are never more connections than the pool may have
