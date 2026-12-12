@ignore
Feature: Vaccine Clinic mock API
  # A fake API that RegressionRunner starts before the tests run, so the suite
  # never depends on an outside server. Each Scenario below is one "route":
  # Karate checks them top to bottom and uses the FIRST one whose condition is true.
  # (@ignore stops the runner from treating this file as a test.)

  Background:
    # runs once when the mock starts - this is our "database"
    * def clinics =
      """
      [
        { id: 1, name: 'Downtown Health Centre', city: 'Toronto',   vaccines: ['flu', 'covid-19'], slotsAvailable: 12 },
        { id: 2, name: 'Lakeside Clinic',        city: 'Toronto',   vaccines: ['flu', 'hpv'],      slotsAvailable: 4 },
        { id: 3, name: 'Harbour Medical',        city: 'Vancouver', vaccines: ['covid-19'],        slotsAvailable: 8 },
        { id: 4, name: 'Old Port Pharmacy',      city: 'Montreal',  vaccines: ['flu'],             slotsAvailable: 0 }
      ]
      """
    * def findClinic = function(id){ var f = karate.filter(clinics, function(c){ return c.id == id }); return f.length ? f[0] : null }

  # GET /clinics with no ?city=  ->  400 Bad Request
  Scenario: pathMatches('/clinics') && methodIs('get') && !paramExists('city')
    * def responseStatus = 400
    * def response = { error: 'city query parameter is required' }

  # GET /clinics?city=Toronto  ->  200 + list of clinics in that city
  Scenario: pathMatches('/clinics') && methodIs('get')
    * def city = paramValue('city').toLowerCase()
    * def response = karate.filter(clinics, function(c){ return c.city.toLowerCase() == city })

  # GET /clinics/1  ->  200 + one clinic, or 404 if the id doesn't exist
  Scenario: pathMatches('/clinics/{id}') && methodIs('get')
    * def clinic = findClinic(pathParams.id)
    * def responseStatus = clinic ? 200 : 404
    * def response = clinic ? clinic : { error: 'clinic not found' }

  # POST /clinics/1/bookings  ->  201 Created + the booking (404 if the clinic doesn't exist)
  Scenario: pathMatches('/clinics/{id}/bookings') && methodIs('post')
    * def clinic = findClinic(pathParams.id)
    * def booking = clinic ? karate.merge(request, { bookingId: java.util.UUID.randomUUID() + '', clinicId: clinic.id, status: 'CONFIRMED' }) : null
    * def responseStatus = clinic ? 201 : 404
    * def response = clinic ? booking : { error: 'clinic not found' }

  # anything else  ->  404
  Scenario:
    * def responseStatus = 404
    * def response = { error: 'not found' }
