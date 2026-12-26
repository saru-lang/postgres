Feature: Commands

  @commands/never-a-command
  Scenario: An argument is never taken for a command
    When a program gives a text with quotes and a command in it as an argument
    Then the server keeps this text and runs nothing of it

  @commands/rows-changed
  Scenario: A command tells how many rows it changed
    When a program adds, changes, deletes or only reads rows
    Then it learns how many were changed

  @commands/rejected
  Scenario: A refused command leaves the connection good
    When the server refuses a command, at once or in the middle of its rows
    Then the program learns the code and the text of the server
    And it can use the same connection for the next command

  @commands/copy
  Scenario: A command that copies is refused
    When a program runs a command that would send or take data to copy
    Then the command fails
    And the program can use the same connection for the next command

  @commands/unread
  Scenario: A result need not be read to its end
    When a program reads one row of many and goes on with something else
    Then the next command gets its own answer

  @commands/late-refusal
  Scenario: A command that is refused at its end has not succeeded
    Given a constraint that the server checks after the rows went out
    When a program adds a row that breaks it, and asks for this row
    Then it learns the code and the text of the server instead of a success

  @commands/lost
  Scenario: A lost connection is told from a refusal
    Given a connection that the server has ended
    When a program uses it
    Then it learns that the connection is lost
    And the next one from the pool works

  @commands/time
  Scenario: An answer that takes too long is given up
    When a command takes longer than the limit of the pool
    Then the program gets a failure at the limit
    And the next command works
