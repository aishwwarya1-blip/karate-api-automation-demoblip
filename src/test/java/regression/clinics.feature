@regression
Feature: Vaccine Clinic API - regression suite

  Background:
    # RegressionRunner sets this to the mock server's address.
    # To test a real API instead: mvn test -Dtest=RegressionRunner -Dclinics.baseUrl=https://your-api
    * url karate.properties['clinics.baseUrl']
    * def clinicSchema =
      """
      {
        id: '#number',
        name: '#string',
        city: '#string',
        vaccines: '#[] #string',
        slotsAvailable: '#number? _ >= 0'
      }
      """

  Scenario: 1. Search clinics by city
    Given path 'clinics'
    And param city = 'Toronto'
    When method get
    Then status 200
    And match response == '#[_ > 0]'
    And match each response == clinicSchema

  Scenario: 2. Get one clinic by id
    Given path 'clinics', 1
    When method get
    Then status 200
    And match response == clinicSchema
    And match response.id == 1
    And match response.name == 'Downtown Health Centre'

  Scenario: 3. Book a vaccine appointment with POST
    * def booking = { patientName: 'Jane Doe', vaccine: 'flu', date: '2027-01-15' }
    Given path 'clinics', 1, 'bookings'
    And request booking
    When method post
    Then status 201
    And match response contains booking
    And match response.bookingId == '#uuid'
    And match response.clinicId == 1
    And match response.status == 'CONFIRMED'

  Scenario: 4. Unknown clinic returns 404 Not Found
    Given path 'clinics', 9999
    When method get
    Then status 404
    And match response.error == 'clinic not found'

  Scenario: 5. Search without a city returns 400 Bad Request
    Given path 'clinics'
    When method get
    Then status 400
    And match response.error == '#string'

  Scenario Outline: 6. Every result matches the searched city: <city>
    Given path 'clinics'
    And param city = '<city>'
    When method get
    Then status 200
    And match each response contains { city: '<city>' }

    Examples:
      | city      |
      | Toronto   |
      | Vancouver |
      | Montreal  |
