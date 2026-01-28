<%@ page language="java" contentType="text/html; charset=UTF-8" %>

<%-- Importing YF packages --%>
<%@ page import="com.hof.data.IpClassBean" %>
<%@ page import="com.hof.manager.IpClassManager" %>
<%@ page import="com.hof.mi.process.MIAdminProcess" %>
<%@ page import="com.hof.mi.web.service.*" %>
<%@ page import="com.hof.util.YFLogger" %>
<%@ page import="com.hof.util.DBAction" %>

<%-- Importing Utility packages --%>
<%@ page import="java.io.*" %>
<%@ page import="java.text.*" %>
<%@ page import="java.net.*" %>
<%@ page import="java.util.stream.*" %>
<%@ page import="java.nio.file.*" %>
<%@ page import="java.nio.charset.*" %>
<%@ page import="java.util.*" %>
<%@ page import="java.util.stream.*" %>

<%
YFLogger log = YFLogger.getLogger("com.aigsinsights.delphilead");
String elqSiteID = "608";
String elqBaseUrl = "https://s"+elqSiteID+".t.eloqua.com";
String postUrl = elqBaseUrl+"/e/f2";
//String postUrl = "https://sandbox.yellowfinbi.com/customcode/delphiLead/dummy.jsp";
Map<String, String[]> parameterMap = new HashMap<>(request.getParameterMap());
Integer errorCode = 0;
String errorMsg = "";
try {
	// check captcha
	String captchaResponse = request.getParameter("g-recaptcha-response");
	//log.info("Received captchaResponse: " + captchaResponse);

	if (captchaResponse == null || captchaResponse.isEmpty()) {
		response.sendRedirect("/form/register?error=captcha");
		return;
	}

	String secretKey = "6Ld6IlMsAAAAAAFYP5cF5TopRBbTnVZHAMb62wjS";
	String verifyUrl = "https://www.google.com/recaptcha/api/siteverify";

	String postDataCaptcha = "secret=" + URLEncoder.encode(secretKey, "UTF-8") +
                  "&response=" + URLEncoder.encode(captchaResponse, "UTF-8");

	//out.println("PostData: " + postDataCaptcha);
	String postResponseCaptcha = postRequest(verifyUrl, postDataCaptcha);
	//out.println(postResponseCaptcha);

	boolean captchaValid = postResponseCaptcha.contains("\"success\": true");

	if (!captchaValid) {
		response.sendRedirect("/form/register?error=captcha");
		return;
	}

	// continue form processing
	SimpleDateFormat formatter = new SimpleDateFormat("yyyyMMddHHmmss");
	String adminName = "support@aigs.co.za";
	String adminPass = "In5!ght5";
	Integer defaultOrg = new Integer(1);
	
	String userFirst = request.getParameter("Name_First");
	String userLast = request.getParameter("Name_Last");
	String userOrg = request.getParameter("company");
	String userOrgRef = userOrg.replaceAll(" ", "_").toLowerCase()+"_"+formatter.format(new Date());
	String userMobile = request.getParameter("busPhone");
	String userEmail = request.getParameter("C_EmailAddress");
	// Default password for new users
	String tempPass = generatePassword(10);
	// User Role to assign to new users
	String userRole = "WEBSITELEAD";
	// User Group to create for new users
	String userGroup = "Leads";
	String userGroupDescription = "Default group for New Leads";
	// Dashboards assigned to new users/group
	String[] userDashboards = {"e7409ff2-f846-44e1-a603-b78ec51b20b9", "f20c11a1-4aa3-4a2c-925a-209ba032558f"};
	String scheme = "https";
	String host = "sandbox.yellowfinbi.com";
	Integer port = 443;
	Boolean secure = (scheme == "https") ? true : false;
	String adminWsdl = "/services/AdministrationService?wsdl";
	
	AdministrationServiceRequest rsr = null;
	AdministrationServiceResponse rs = null;
	AdministrationServiceService ts = new AdministrationServiceServiceLocator(host, port, adminWsdl, secure);
	AdministrationServiceSoapBindingStub rssbs = (AdministrationServiceSoapBindingStub) ts.getAdministrationService();
	AdministrationPerson person = null;
	AdministrationClientOrg client = null;
	AdministrationGroup group = null;
	
	// Check if user exists
	rsr = new AdministrationServiceRequest();
	person = new AdministrationPerson();
	person.setUserId(userEmail);
	rsr.setPerson(person);
	rsr.setLoginId(adminName);
	rsr.setPassword(adminPass);
	rsr.setOrgId(defaultOrg);
	rsr.setFunction("GETUSER");
	rs = rssbs.remoteAdministrationCall(rsr);
	
	errorCode = 0;
	errorMsg = "";
	if ("SUCCESS".equals(rs.getStatusCode())) {
		errorMsg = "User " + userEmail + " already exist.";
		log.info(errorMsg);
		
		// Get user client orgs
		rsr = new AdministrationServiceRequest();
		person = new AdministrationPerson();
		person.setUserId(userEmail);
		rsr.setPerson(person);
		rsr.setLoginId(adminName);
		rsr.setPassword(adminPass);
		rsr.setOrgId(defaultOrg);
		rsr.setFunction("GETUSERACCESS");
		rs = rssbs.remoteAdministrationCall(rsr);
		
		errorCode = 0;
		errorMsg = "";
		if ("SUCCESS".equals(rs.getStatusCode())) {
			errorMsg = "User org(s) retrieved successfully";
			log.info(errorMsg);
			for (AdministrationClientOrg aclient: rs.getClients()) {
				if (!aclient.getClientReferenceId().equals("")) {
					userOrg = aclient.getClientName();
					userOrgRef = aclient.getClientReferenceId();
				}
			}
			
			// Reset user password
			//rsr = new AdministrationServiceRequest();
			//person = new AdministrationPerson();
			//person.setUserId(userEmail);
			//person.setPassword(tempPass);
			//rsr.setPerson(person);
			//rsr.setLoginId(adminName);
			//rsr.setPassword(adminPass);
			//rsr.setOrgId(defaultOrg);
			//rsr.setFunction("CHANGEPASSWORD");
			//rs = rssbs.remoteAdministrationCall(rsr);
			
			errorCode = 0;
			errorMsg = "";
			//if ("SUCCESS".equals(rs.getStatusCode())) {
			try {
				DBAction db = new DBAction();
				IpClassManager icm = new IpClassManager();
				IpClassBean icb = icm.findIpClass(db, userEmail, true);
				MIAdminProcess.resetUserPassword(db, icb, tempPass);
				db.commit();
				errorMsg = "User " + userEmail + " password was reset successfully.";
				log.info(errorMsg);
				
				parameterMap.put("SERVER_URL", new String[]{scheme + "://" + host + ((port==80 || port==443) ? "" : ":" + port)});
				parameterMap.put("USER_NAME", new String[]{userEmail});
				parameterMap.put("TEMP_PASSWORD", new String[]{tempPass});
				parameterMap.put("TENANT_NAME", new String[]{userOrg});
				parameterMap.put("TENANT_ID", new String[]{userOrgRef});
				parameterMap.put("STATUS", new String[]{"UPDATE"});
				parameterMap.put("ERROR_MSG", new String[]{""});
				
				if (!parameterMap.containsKey("elqFormSubmissionToken") || (parameterMap.containsKey("elqFormSubmissionToken") && parameterMap.get("elqFormSubmissionToken")[0].equals(""))) {
					String tokenUrl = elqBaseUrl + "/e/formsubmittoken?elqSiteID="+elqSiteID;
					String paramValue = postRequest(tokenUrl, "");
					parameterMap.put("elqFormSubmissionToken", new String[]{paramValue});
				}

				String postData = convertMapToParameterString(parameterMap);
				log.debug("PostData: " + postData);
				String postResponse = postRequest(postUrl, postData);
				out.println(postResponse);
				return;
			//} else {
			//	errorCode = rs.getErrorCode();
			//	errorMsg = "Error : Failed to reset User password, Code: " + errorCode + ", Detail : " + WebserviceException.getErrorString(errorCode);
			//	log.error(errorMsg);
			//	errorMsg = errorCode + ":" + WebserviceException.getErrorString(errorCode);
			//}
			} catch (Exception e) {
				errorCode = 500;
				errorMsg = "Error : Failed to reset User password<br>Description : " + e.getMessage();
			}
		} else {
			errorCode = rs.getErrorCode();
			errorMsg = "Error: Failed to get Users client orgs, Code: " + errorCode + ", Detail : " + WebserviceException.getErrorString(errorCode);
			log.error(errorMsg);
			errorMsg = errorCode + ":" + WebserviceException.getErrorString(errorCode);
		}
		if (errorCode != 0) {
			parameterMap.put("STATUS", new String[]{"ERROR"});
			parameterMap.put("ERROR_MSG", new String[]{errorMsg});
			String postData = convertMapToParameterString(parameterMap);
			log.debug("PostData: " + postData);
			String postResponse = postRequest(postUrl, postData);
			//out.println("ERRORCODE = " + errorCode + ", ERROR_MSG = " + errorMsg + ", POST_DATA" +  postData);
			
			out.println(postResponse);
			return;
		}
	} else if (rs.getErrorCode() == 8) {
		errorMsg = "User " + userEmail + " does not exist, creating user.";
		log.info(errorMsg);
		// Get list of Client Orgs
		rsr = new AdministrationServiceRequest();
		rsr.setLoginId(adminName);
		rsr.setPassword(adminPass);
		rsr.setOrgId(defaultOrg);
		rsr.setFunction("LISTCLIENTS");
		rs = rssbs.remoteAdministrationCall(rsr);
		
		errorCode = 0;
		errorMsg = "";
		if ("SUCCESS".equals(rs.getStatusCode())) {
			errorMsg = "Client org(s) retrieved successfully, checking matches";
			log.info(errorMsg);
			Boolean client_exists = false;
			for (int x=0; x < rs.getClients().length; x++) {
				client = rs.getClients()[x];
				if (userOrg.equals(client.getClientName())) {
					//client_exists = true;
					Random rnd = new Random();
					Integer randomNum = rnd.nextInt(1000 - 0 + 1) + 0;
					userOrg = userOrg+"_"+randomNum;
					//client_exists = false;
				}
			}
			if (!(client_exists)) {
				// Creat Client Org
				rsr = new AdministrationServiceRequest();
				client = new AdministrationClientOrg ();
				client.setClientName(userOrg);
				client.setClientReferenceId(userOrgRef);
				client.setDefaultOrg(false);
				client.setTimeZoneCode("AFRICA/HARARE");
				rsr.setClient(client);
				rsr.setLoginId(adminName);
				rsr.setPassword(adminPass);
				rsr.setOrgId(defaultOrg);
				rsr.setFunction("CREATECLIENT");
				rs = rssbs.remoteAdministrationCall(rsr);
				
				errorCode = 0;
				errorMsg = "";
				if ("SUCCESS".equals(rs.getStatusCode())) {
					errorMsg = "Client org created successfully";
					log.info(errorMsg);
					
					// Get a list of User Groups
					rsr = new AdministrationServiceRequest();
					rsr.setLoginId(adminName);
					rsr.setPassword(adminPass);
					rsr.setOrgId(defaultOrg);
					rsr.setOrgRef(userOrgRef);
					rsr.setFunction("LISTGROUPS");
					rs = rssbs.remoteAdministrationCall(rsr);
					
					errorCode = 0;
					errorMsg = "";
					if ("SUCCESS".equals(rs.getStatusCode())) {
						errorMsg = "User groups retrieved successfully, checking matches";
						log.info(errorMsg);
						Boolean group_exists = false;
						for (int y=0; y < rs.getGroups().length; y++) {
							group = rs.getGroups()[y];
							if (userGroup.equals(group.getGroupName())) {
								group_exists = true;
							}
						}
						if (!(group_exists)) {
							// Create User Group
							rsr = new AdministrationServiceRequest();
							group = new AdministrationGroup ();
							group.setGroupName(userGroup);
							group.setGroupDescription(userGroupDescription);
							rsr.setGroup(group);
							rsr.setLoginId(adminName);
							rsr.setPassword(adminPass);
							rsr.setOrgId(defaultOrg);
							rsr.setOrgRef(userOrgRef);
							rsr.setFunction("CREATEGROUP");
							rs = rssbs.remoteAdministrationCall(rsr);
							
							errorCode = 0;
							errorMsg = "";
							if ("SUCCESS".equals(rs.getStatusCode())) {
								errorMsg = "User group " + userGroup + " created successfully";
								log.info(errorMsg);
								// Assign default dashboards to User Group
								rsr = new AdministrationServiceRequest();
								group = new AdministrationGroup ();
								group.setGroupName(userGroup);
								rsr.setGroup(group);
								ContentResource[] resources = new ContentResource[userDashboards.length];
								for (int i = 0; i < userDashboards.length; i++) {
									resources[i] = new ContentResource();
									resources[i].setResourceType("GROUP");
									resources[i].setResourceUUID(userDashboards[i]);
								}
								rsr.setContentResources(resources);
								rsr.setLoginId(adminName);
								rsr.setPassword(adminPass);
								rsr.setOrgId(defaultOrg);
								rsr.setOrgRef(userOrgRef);
								rsr.setFunction("ASSIGNDEFAULTDASHBOARD");
								rs = rssbs.remoteAdministrationCall(rsr);
								
								errorCode = 0;
								errorMsg = "";
								if ("SUCCESS".equals(rs.getStatusCode())) {
									errorMsg = "Default Dashboard assigned to user group " + userGroup + " successfully";
									log.info(errorMsg);
									// Create New User
									rsr = new AdministrationServiceRequest();
									person = new AdministrationPerson();
									person.setUserId(userEmail);
									person.setFirstName(userFirst);
									person.setLastName(userLast);
									person.setRoleCode(userRole);
									person.setPassword(tempPass);
									person.setEmailAddress(userEmail);
									person.setLanguageCode("EN");
									rsr.setPerson(person);
									rsr.setLoginId(adminName);
									rsr.setPassword(adminPass);
									rsr.setOrgId(defaultOrg);
									rsr.setOrgRef(userOrgRef);
									rsr.setFunction("ADDUSER");
									rs = rssbs.remoteAdministrationCall(rsr);
									
									errorCode = 0;
									errorMsg = "";
									if ("SUCCESS".equals(rs.getStatusCode())) {
										errorMsg = "User " + userEmail + " ceated successfully";
										log.info(errorMsg);
										// Assign User to Group
										rsr = new AdministrationServiceRequest();
										person = new AdministrationPerson();
										person.setUserId(userEmail);
										rsr.setPerson(person);
										group = new AdministrationGroup ();
										group.setGroupName(userGroup);
										rsr.setGroup(group);
										rsr.setLoginId(adminName);
										rsr.setPassword(adminPass);
										rsr.setOrgId(defaultOrg);
										rsr.setOrgRef(userOrgRef);
										rsr.setFunction("INCLUDEUSERINGROUP");
										rs = rssbs.remoteAdministrationCall(rsr);
										
										errorCode = 0;
										errorMsg = "";
										if ("SUCCESS".equals(rs.getStatusCode())) {
											errorMsg = "Added User " + userEmail + " to the User group " + userGroup + " sucessfully.";
											log.info(errorMsg);
											
											// Import Content Folders
											rsr = new AdministrationServiceRequest();
											Path path = Paths.get(request.getServletContext().getRealPath("/customcode/delphiLead/assets/"), "importFolders.xml");
											byte[] data = Files.readAllBytes(path);
											
											rsr.setLoginId(adminName);
											rsr.setPassword(adminPass);
											rsr.setOrgId(defaultOrg);
											rsr.setOrgRef(userOrgRef);
											rsr.setFunction("IMPORTCONTENTNOVALIDATION");
											rsr.setParameters( new String[] { com.hof.util.Base64.encodeBytes(data) } );
											rs = rssbs.remoteAdministrationCall(rsr);
											if ("SUCCESS".equals(rs.getStatusCode())) {
												errorMsg = "Content Imported to client " + userOrgRef + " sucessfully";
												log.info(errorMsg);
											} else {
												errorCode = rs.getErrorCode();
												errorMsg = "Error : Failed to import Content Folders, Code: " + errorCode + ", Detail : " + WebserviceException.getErrorString(errorCode);
												log.warn(errorMsg);
												errorMsg = errorCode + ":" + WebserviceException.getErrorString(errorCode);
											}
											
											parameterMap.put("SERVER_URL", new String[]{scheme + "://" + host + ((port==80 || port==443) ? "" : ":" + port)});
											parameterMap.put("USER_NAME", new String[]{userEmail});
											parameterMap.put("TEMP_PASSWORD", new String[]{tempPass});
											parameterMap.put("TENANT_NAME", new String[]{userOrg});
											parameterMap.put("TENANT_ID", new String[]{userOrgRef});
											parameterMap.put("STATUS", new String[]{"NEW"});
											parameterMap.put("ERROR_MSG", new String[]{""});
											
											String postData = convertMapToParameterString(parameterMap);
											log.debug("PostData: " + postData);
											String postResponse = postRequest(postUrl, postData);
											//out.println("ERRORCODE = " + errorCode + ", ERROR_MSG = " + errorMsg + ", POST_DATA" +  postData);
											out.println(postResponse);
											return;
										} else {
											errorCode = rs.getErrorCode();
											errorMsg = "Error : Failed to link User to Group, Code: " + errorCode + ", Detail : " + WebserviceException.getErrorString(errorCode);
											log.error(errorMsg);
											errorMsg = errorCode + ":" + WebserviceException.getErrorString(errorCode);
										}
									} else {
										errorCode = rs.getErrorCode();
										errorMsg = "Error : Failed to create User, Code: " + errorCode + ", Detail : " + WebserviceException.getErrorString(errorCode);
										log.error(errorMsg);
										errorMsg = errorCode + ":" + WebserviceException.getErrorString(errorCode);
									}
								} else {
									errorCode = rs.getErrorCode();
									errorMsg = "Error : Failed to assign User Content, Code: " + errorCode + ", Detail : " + WebserviceException.getErrorString(errorCode);
									log.error(errorMsg);
									errorMsg = errorCode + ":" + WebserviceException.getErrorString(errorCode);
								}
							} else {
								errorCode = rs.getErrorCode();
								errorMsg = "Error : Failed to create User Group, Code: " + errorCode + ", Detail : " + WebserviceException.getErrorString(errorCode);
								log.error(errorMsg);
								errorMsg = errorCode + ":" + WebserviceException.getErrorString(errorCode);
							}
						}
					} else {
						errorCode = rs.getErrorCode();
						errorMsg = "Error : Failed to get Group List, Code: " + errorCode + ", Detail : " + WebserviceException.getErrorString(errorCode);
						log.error(errorMsg);
						errorMsg = errorCode + ":" + WebserviceException.getErrorString(errorCode);
					}
				} else {
					errorCode = rs.getErrorCode();
					errorMsg = "Error : Failed to create Client Org, Code: " + errorCode + ", Detail : " + WebserviceException.getErrorString(errorCode);
					log.error(errorMsg);
					errorMsg = errorCode + ":" + WebserviceException.getErrorString(errorCode);
				}
			}
		} else {
			errorCode = rs.getErrorCode();
			errorMsg = "Error : Failed to get Client List, Code: " + errorCode + ", Detail : " + WebserviceException.getErrorString(errorCode);
			log.error(errorMsg);
			errorMsg = errorCode + ":" + WebserviceException.getErrorString(errorCode);
		}
	} else {
		errorCode = rs.getErrorCode();
		errorMsg = "Error : Failed to get User, Code: " + errorCode + ", Detail : " + WebserviceException.getErrorString(errorCode);
		log.error(errorMsg);
		errorMsg = errorCode + ":" + WebserviceException.getErrorString(errorCode);
	}
} catch (Exception e) {
	errorCode = 500;
	errorMsg = "Error : Unknown Error, Code: " + errorCode + ", Detail : " + e.getMessage();
	errorMsg = errorCode + ":" + "Unknown Error";
}
//response.sendRedirect(request.getParameter("returnTo")+"?code="+errorCode+"&msg="+errorMsg);
if (errorCode != 0) {
	parameterMap.put("STATUS", new String[]{"ERROR"});
	parameterMap.put("ERROR_MSG", new String[]{errorMsg});
	String postData = convertMapToParameterString(parameterMap);
	
	log.debug("PostData: " + postData);
	String postResponse = postRequest(postUrl, postData);
	out.println(postResponse);
	return;
}
%>
<%!
	String generatePassword(int length) {
		String characters = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789-_";
		StringBuilder randomString = new StringBuilder();
		Random random = new Random();
		
		for (int i = 0; i < length; i++) {
			int index = random.nextInt(characters.length());
			randomString.append(characters.charAt(index));
		}
		return randomString.toString();
	}
	
	public static String convertMapToParameterString(Map<String, String[]> dataMap) {
		StringBuilder paramString = new StringBuilder();
		try {
			for (Map.Entry<String, String[]> entry : dataMap.entrySet()) {
				String key = URLEncoder.encode(entry.getKey(), StandardCharsets.UTF_8.toString());
				String[] values = entry.getValue();
				
				// Join the array values with a delimiter (e.g., comma)
				String joinedValues = Arrays.stream(values)
											.map(value -> {
												try {
													return URLEncoder.encode(value, StandardCharsets.UTF_8.toString());
												} catch (Exception e) {
													throw new RuntimeException(e);
												}
											})
											.collect(Collectors.joining(",")); // Use comma as a delimiter
				
				if (paramString.length() > 0) {
						paramString.append("&"); // Append '&' for subsequent parameters
				}
				paramString.append(key).append("=").append(joinedValues);
			}
		} catch (Exception e) {
			e.printStackTrace();
			return null; // Handle encoding exceptions as needed
		}
		return paramString.toString();
	}
	
	String postRequest(String postUrl, String postData) throws MalformedURLException, IOException {
		URL url = new URL(postUrl);
		HttpURLConnection conn = (HttpURLConnection) url.openConnection();
		conn.setRequestMethod("POST");
		conn.setDoOutput(true);
		
		OutputStream os = conn.getOutputStream();
		os.write(postData.getBytes());
		os.flush();
		os.close();
		
		int responseCode = conn.getResponseCode();
		BufferedReader in = new BufferedReader(new InputStreamReader(conn.getInputStream()));
		String inputLine;
		StringBuffer postresponse = new StringBuffer();
		
		while ((inputLine = in.readLine()) != null) {
			postresponse.append(inputLine);
		}
		in.close();
		
		return postresponse.toString();
	}
%>
<br>