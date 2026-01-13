public abstract class SL_AbstractHttpServiceConsumer {
	public static final Integer STATUS_RESPONSE_OK = 200;

	@TestVisible
	private static Logger logger;
	private static Integer numOfCallouts = 0;

	private Boolean paramSet = false;

	static {
		if( IntegrationSettings__c.getInstance().EnableCalloutsLogging__c ) {
			logger = new Logger();
		}
	}

	@TestVisible
	class Logger implements Queueable {
		private List<CalloutLog__c> entries = new List<CalloutLog__c>();

		public void addEntry(HttpRequest request, HttpResponse response, DateTime requestTime) {
			List<String> endpointParts = request.getEndpoint().split('\\?', 2);
			entries.add(new CalloutLog__c(
					RequestBody__c = (endpointParts.size() > 1 ? 'QUERY STRING: ?' + endpointParts[1] + '\n\n' : '') + request.getBody(),
					ResponseBody__c = response.getBody(),
					Endpoint__c = endpointParts[0],
					Type__c =  response.getStatusCode() == SL_AbstractHttpServiceConsumer.STATUS_RESPONSE_OK
							? 'INFO' : 'ERROR',
					RequestTime__c = requestTime,
					ResponseTime__c = DateTime.now(), // log entry is created immediately after response is received
					HttpStatusCode__c = response.getStatusCode()
			));
		}

		public void execute(QueueableContext context) {
			this.flush();
		}

		public void flush() {
			Database.DMLOptions options = new Database.DMLOptions();
			options.allowFieldTruncation = true;
			List<Database.SaveResult> sr = Database.insert( entries, options );

			List<CalloutLog__c> entries = new List<CalloutLog__c>();
		}
	}

	public class HttpException extends Exception {
		private HttpResponse response;

		public HttpException( HttpResponse response, String message ) {
			this.response = response;
			this.setMessage( message );
		}

		public HttpResponse getResponse() {
			return response;
		}
	}

	protected Http http;
	protected HttpRequest request;
	protected HttpResponse response;

	protected Map<String, String> params = new Map<String, String>();

	protected SL_AbstractHttpServiceConsumer( String method, String endpoint ) {
		this.http = new Http();
		this.init( method, endpoint );
	}

	public static Integer getNumOfCallouts() {
		return numOfCallouts;
	}

	// flushes all log messages if any
	public static void flushLog() {
		flushLog( false );
	}

	public static void flushLog( Boolean isAsync ) {
		if(logger != null) {
			if(isAsync) {
				System.enqueueJob( logger );
			}
			else {
				logger.flush();
			}
		}
	}

	protected void init( String method, String endpoint ) {
		this.request = new HttpRequest();
		this.request.setMethod( method );
		this.request.setEndpoint( endpoint );
	}

	protected virtual HttpResponse send() {
		if (!paramSet && !params.isEmpty()) {
			String pq = '';

			for (String p : params.keySet()) {
				pq += '&' + p + '=' + params.get(p);
			}

			this.request.setEndpoint(this.request.getEndpoint() + '?' + pq.substring(1));
			this.paramSet = true;
		}

		System.debug( Logginglevel.INFO, 'REQUESTING: ' + this.request.getEndpoint() );
		System.debug( Logginglevel.INFO, 'PAYLOAD: ' + this.request.getBody() );
		DateTime requestTime = DateTime.now();
		response = this.http.send( this.request );

		if( logger != null ) logger.addEntry( this.request, response, requestTime );

		numOfCallouts++;

		System.debug( Logginglevel.INFO, 'RESPONSE: ' + response.getBody() );

		return this.handleStatus(response);
	}

	public void setParam(String name, String value) {
		params.put( name, value );
	}

	public String getParam(String name) {
		return params.get(name);
	}

	private HttpResponse handleStatus( HttpResponse response ) {
		if(response.getStatusCode() == STATUS_RESPONSE_OK) {
			return response;
		}

		throw new HttpException( response, 'Server returned unexpected HTTP Response code: ' + response.getStatusCode() + '. Status: ' + response.getStatus() );
	}
}