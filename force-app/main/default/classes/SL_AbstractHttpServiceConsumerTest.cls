/**
 * Created by michaelwilliams on 1/24/19.
 */

@IsTest
private class SL_AbstractHttpServiceConsumerTest {
	abstract class DummyIntegration extends SL_AbstractHttpServiceConsumer {
		public DummyIntegration(String method, String endpoint) {
			super(method, 'endpoint/' + endpoint);
			logger = new Logger(); // THIS IS FOR TEST PURPOSES ONLY, LOGGING IS CONTROLLED BY Integration Settings
		}
	}

	private class DummyIntegrationGet extends DummyIntegration {
		public DummyIntegrationGet(String service) {
			super('GET', service);
			setParam('param1', 'a');
		}

		public HttpResponse call() {
			return send();
		}
	}

	@IsTest
	static void testBehaviorSuccess() {
		Test.setMock(HttpCalloutMock.class, new SL_AbstractHttpServiceConsumerMock());

		DummyIntegrationGet caller = new DummyIntegrationGet('success');
		System.assertEquals(caller.getParam('param1'), 'a', 'getParams test');

		HttpResponse response = caller.call();
		System.assertEquals('success response', response.getBody(), 'correct response');
		System.assertEquals(1, SL_AbstractHttpServiceConsumer.getNumOfCallouts(), 'getNumOfCallouts test');

		SL_AbstractHttpServiceConsumer.flushLog();

		CalloutLog__c log = [SELECT HttpStatusCode__c FROM CalloutLog__c];
		System.assertEquals(log.HttpStatusCode__c, 200, 'CalloutLog inserted correctly');
	}

	@IsTest
	static void testBehaviorError() {
		Test.setMock(HttpCalloutMock.class, new SL_AbstractHttpServiceConsumerMock());

		DummyIntegrationGet caller = new DummyIntegrationGet('error');
		try {
			caller.call();
			System.assert(false, 'should throw an exception before this');
		}

		catch (Exception e) {
			System.assertEquals('SL_AbstractHttpServiceConsumer.HttpException', e.getTypeName(), 'correct exception');
			System.assert(e.getMessage().contains('400'), 'exception message contains status code');
			SL_AbstractHttpServiceConsumer.flushLog();
		}

		System.assertEquals(1, SL_AbstractHttpServiceConsumer.getNumOfCallouts(), 'getNumOfCallouts test');

		CalloutLog__c log = [SELECT HttpStatusCode__c FROM CalloutLog__c];
		System.assertEquals(log.HttpStatusCode__c, 400, 'CalloutLog inserted correctly');
	}
}