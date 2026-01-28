<%@ page language="java" contentType="text/html; charset=UTF-8" %>
<%@ page import="com.hof.util.*, java.util.*, java.text.*" %> 
<%@ page import="com.hof.web.form.*" %>
<%@ page import="java.nio.file.*" %>
<%@ page import="com.hof.mi.web.service.*" %>

<%
SimpleDateFormat formatter = new SimpleDateFormat("yyyyMMdd");
String adminName = "support@aigs.co.za";
String adminPass = "In5!ght5";
Integer defaultOrg = new Integer(1);

String userFirst = request.getParameter("firstName");
String userLast = request.getParameter("lastName");
String userOrg = request.getParameter("company");
String userOrgRef = formatter.format(new Date())+"_"+userOrg.replaceAll(" ", "_").toLowerCase();
String userMobile = request.getParameter("mobileNumber");
String userEmail = request.getParameter("emailAddress");
String userPass = "test";
String userRole = "WEBSITELEAD";

String scheme = request.getScheme();
String host = request.getServerName();
Integer port = request.getServerPort();
String adminWsdl = "/services/AdministrationService?wsdl";
Boolean secure = (scheme == "https") ? true : false;

String[] errorMsgs = new String[50];
//errorMsgs[-2] = "UNKNOWN_ERROR";
//errorMsgs[-1] = "CANNOT_CONNECT";
errorMsgs[0] = "NO_ERROR";
errorMsgs[1] = "USER_NOT_AUTHENTICATED";
errorMsgs[2] = "NO_WEBSERVICE_ACCESS";
errorMsgs[3] = "PERSON_REQUIRED";
errorMsgs[4] = "COULD_NOT_CREATE_PERSON";
errorMsgs[5] = "COULD_NOT_RELOAD_LICENCE";
errorMsgs[6] = "LOGIN_ALREADY_IN_USE";
errorMsgs[7] = "COULD_NOT_DELETE_PERSON";
errorMsgs[8] = "COULD_NOT_FIND_PERSON";
errorMsgs[9] = "LICENCE_BREACH";
errorMsgs[10] = "COULD_NOT_LOAD_REPORT_ACCESS";
errorMsgs[11] = "COULD_NOT_LOAD_REPORT_LIST";
errorMsgs[12] = "COULD_NOT_FIND_GROUP";
errorMsgs[13] = "GROUP_EXISTS";
errorMsgs[14] = "BIRT_OBJECT_NULL";
errorMsgs[15] = "BIRT_OBJECT_NO_DATA";
errorMsgs[16] = "BIRT_SOURCE_MISSING";
errorMsgs[17] = "BIRT_COULD_NOT_SAVE";
errorMsgs[18] = "BIRT_COULD_NOT_SAVE_BIRT_FILE";
errorMsgs[19] = "COULD_NOT_UPDATE_PASSWORD";
errorMsgs[20] = "UNKNOWN_WEBSERVICE_FUNCTION";
errorMsgs[21] = "INVALID_CLIENT_REFERENCE";
errorMsgs[22] = "CLIENT_EXISTS";
errorMsgs[23] = "COULD_NOT_FIND_REPORT";
errorMsgs[24] = "REPORT_IS_DRAFT";
errorMsgs[25] = "COULD_NOT_AUTHENTICATE_USER";
errorMsgs[26] = "UNSECURE_LOGON_NOT_ENABLED";
errorMsgs[27] = "ROLE_NOT_FOUND";
errorMsgs[28] = "COULD_NOT_LOAD_FAVOURITES";
errorMsgs[29] = "RESPONSE_IS_TOO_LARGE";
errorMsgs[30] = "SOURCE_NOT_FOUND";
errorMsgs[31] = "EMPTY_RECIPIENT_LIST";
errorMsgs[32] = "BROADCAST_FAILED";
errorMsgs[33] = "FILTERVALUES_FAILED";
errorMsgs[34] = "CLIENT_ORGS_DISABLED";
errorMsgs[35] = "DASHBOARD_TAB_NOT_FOUND";
errorMsgs[36] = "SCHEDULE_NULL";
errorMsgs[37] = "UNKNOWN_STATUS_CODE";
errorMsgs[38] = "PASSWORD_REQUIREMENTS_NOT_MET";
errorMsgs[39] = "LOGIN_MAXIMUM_ATTEMPTS";
errorMsgs[40] = "UNABLE_TO_EXPORT";
errorMsgs[41] = "IMPORT_FILE_NOT_FOUND";
errorMsgs[42] = "IMPORT_VERSION_INCOMPATIBLE";
errorMsgs[43] = "IMPORT_IS_EMPTY";
errorMsgs[44] = "COULD_NOT_FIND_VIEW";
errorMsgs[45] = "COULD_NOT_FIND_SOURCE";
errorMsgs[46] = "COULD_NOT_FIND_CONTENT";
errorMsgs[47] = "PARAMETER_NOT_PASSED";
errorMsgs[48] = "EMAIL_ADDRESS_IN_USE";
errorMsgs[49] = "";

AdministrationServiceRequest rsr = null;
AdministrationServiceResponse rs = null;
AdministrationServiceService ts = new AdministrationServiceServiceLocator(host, port, adminWsdl, secure);
AdministrationServiceSoapBindingStub rssbs = (AdministrationServiceSoapBindingStub) ts.getAdministrationService();
AdministrationPerson person = null;
AdministrationClientOrg client = null;
AdministrationGroup group = null;

rsr = new AdministrationServiceRequest();
person = new AdministrationPerson();
person.setUserId(userEmail);
rsr.setPerson(person);
rsr.setLoginId(adminName);
rsr.setPassword(adminPass);
rsr.setOrgId(defaultOrg);
rsr.setFunction("GETUSER");
rs = rssbs.remoteAdministrationCall(rsr);

Integer errorCode = 0;
String errorMsg = "";
if ("SUCCESS".equals(rs.getStatusCode())) {
	errorMsg = "User "+userEmail+" already exists";
} else if (rs.getErrorCode() == 8) {
	
	rsr = new AdministrationServiceRequest();
	rsr.setLoginId(adminName);
	rsr.setPassword(adminPass);
	rsr.setOrgId(defaultOrg);
	rsr.setFunction("LISTCLIENTS");
	rs = rssbs.remoteAdministrationCall(rsr);
	
	errorCode = 0;
	errorMsg = "";
	if ("SUCCESS".equals(rs.getStatusCode())) {
		Boolean exists = true;
		String tempOrg = userOrg;
		while(exists == true) {
			exists = false;
			for (int x=0; x < rs.getClients().length; x++) {
				client = rs.getClients()[x];
				if (tempOrg.equals(client.getClientName())) {
					exists = true;
					Random rnd = new Random();
					Integer randomNum = rnd.nextInt(1000 - 0 + 1) + 0;
					tempOrg = userOrg+"_"+randomNum;
				}
			}
		}
		userOrg = tempOrg;
		userOrgRef = formatter.format(new Date())+"_"+userOrg.replaceAll(" ", "_").toLowerCase();
		if (!(exists)) {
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
				//Get Administrator Group Users
				rsr = new AdministrationServiceRequest();
				rsr.setLoginId(adminName);
				rsr.setPassword(adminPass);
				rsr.setOrgId(defaultOrg);
				rsr.setFunction("GETGROUP");
				AdministrationGroup admingroup = new AdministrationGroup();
				admingroup.setGroupName("Administrators");
				rsr.setGroup(admingroup);
				rs = rssbs.remoteAdministrationCall(rsr);

				//Add administrator group to client
				if ("SUCCESS".equals(rs.getStatusCode()) ) {
					group = rs.getGroup();
					for (AdministrationGroupMember member: group.getGroupMembers()){
						rsr = new AdministrationServiceRequest();
						rsr.setLoginId(adminName);
						rsr.setPassword(adminPass);
						rsr.setOrgId(defaultOrg);
						rsr.setFunction("ADDUSERACCESS");
						AdministrationPerson ap = new AdministrationPerson();
						ap.setUserId(member.getLoginId());            
						rsr.setPerson(ap);
						AdministrationClientOrg ac = new AdministrationClientOrg();
						ac.setClientReferenceId(userOrgRef);                  
						rsr.setClient(ac);
						rs = rssbs.remoteAdministrationCall(rsr);

						if ("SUCCESS".equals(rs.getStatusCode()) ) {
							System.out.println("Successfully added administrators to Client Org");
						}else{
							errorCode = rs.getErrorCode();
							errorMsg = "Error : Failed to add user to Client Org<br>Description : " + errorMsgs[errorCode];
						}
					}
				} else {
					errorCode = rs.getErrorCode();
					errorMsg = "Error : Failed to get administrators group information<br>Description : " + errorMsgs[errorCode];
				}
				
				//Create User Group
				rsr = new AdministrationServiceRequest();
				rsr.setLoginId(adminName);
				rsr.setPassword(adminPass);
				rsr.setOrgId(defaultOrg);
				rsr.setOrgRef(userOrgRef);
				rsr.setFunction("LISTGROUPS");
				rs = rssbs.remoteAdministrationCall(rsr);
				
				exists = false;
				errorCode = 0;
				errorMsg = "";
				if ("SUCCESS".equals(rs.getStatusCode())) {
					for (int y=0; y < rs.getGroups().length; y++) {
						group = rs.getGroups()[y];
						if ("Leads".equals(group.getGroupName())) {
							exists = true;
						}
					}
					if (!(exists)) {
						rsr = new AdministrationServiceRequest();
						group = new AdministrationGroup ();
						group.setGroupName("Leads");
						group.setGroupDescription("Default group for New Leads");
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
							rsr = new AdministrationServiceRequest();
							group = new AdministrationGroup ();
							group.setGroupName("Leads");
							rsr.setGroup(group);
							ContentResource[] resources = new ContentResource[2];
							resources[0] = new ContentResource();
							resources[0].setResourceType("GROUP");
							resources[0].setResourceUUID("1e68d9cc-fa5a-44e2-816d-782aa40ceeae");
							resources[1] = new ContentResource();
							resources[1].setResourceType("GROUP");
							resources[1].setResourceUUID("e7409ff2-f846-44e1-a603-b78ec51b20b9");
							rsr.setContentResources(resources);
							rsr.setLoginId(adminName);
							rsr.setPassword(adminPass);
							rsr.setOrgId(defaultOrg);
							rsr.setOrgRef(userOrgRef);
							rsr.setFunction("ASSIGNDEFAULTDASHBOARD");
							rs = rssbs.remoteAdministrationCall(rsr);
							
							errorCode = 0;
							errorMsg = "";
							
							//Add User To Group
							if ("SUCCESS".equals(rs.getStatusCode())) {
								rsr = new AdministrationServiceRequest();
								person = new AdministrationPerson();
								person.setUserId(userEmail);
								person.setFirstName(userFirst);
								person.setLastName(userLast);
								person.setRoleCode(userRole);
								person.setPassword(userPass);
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
									rsr = new AdministrationServiceRequest();
									person = new AdministrationPerson();
									person.setUserId(userEmail);
									rsr.setPerson(person);
									group = new AdministrationGroup ();
									group.setGroupName("Leads");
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
										errorMsg = "Successfully created User "+userEmail;
										rsr = new AdministrationServiceRequest();
										Path path = Paths.get(request.getServletContext().getRealPath("/customcode/createLead/"), "importFolders.xml");
										byte[] data = Files.readAllBytes(path);
										
										rsr.setLoginId(adminName);
										rsr.setPassword(adminPass);
										rsr.setOrgId(defaultOrg);
										rsr.setOrgRef(userOrgRef);
										rsr.setFunction("IMPORTCONTENTNOVALIDATION");
										rsr.setParameters( new String[] { com.hof.util.Base64.encodeBytes(data) } );
										rs = rssbs.remoteAdministrationCall(rsr);
										if ("SUCCESS".equals(rs.getStatusCode())) {
										} else {
											errorCode = rs.getErrorCode();
											errorMsg = "Error : Failed to import Content Folders<br>Description : "+errorMsgs[errorCode];
										}
									} else {
										errorCode = rs.getErrorCode();
										errorMsg = "Error : Failed to link User to Group<br>Description : "+errorMsgs[errorCode];
									}
								} else {
									errorCode = rs.getErrorCode();
									errorMsg = "Error : Failed to create User<br>Description : "+errorMsgs[errorCode];
								}
							} else {
								errorCode = rs.getErrorCode();
								errorMsg = "Error : Failed to assign User Content<br>Description : "+errorMsgs[errorCode];
							}
						} else {
							errorCode = rs.getErrorCode();
							errorMsg = "Error : Failed to create User Group<br>Description : "+errorMsgs[errorCode];
						}
						
					}
				} else {
					errorCode = rs.getErrorCode();
					errorMsg = "Error : Failed to get Group List<br>Description : "+errorMsgs[errorCode];
				}
			} else {
				errorCode = rs.getErrorCode();
				errorMsg = "Error : Failed to create Client Org<br>Description : "+errorMsgs[errorCode];
			}
		}
	} else {
		errorCode = rs.getErrorCode();
		errorMsg = "Error : Failed to get Client List<br>Description : "+errorMsgs[errorCode];
	}
} else {
	errorCode = rs.getErrorCode();
	errorMsg = "Error : Failed to get User<br>Description : "+errorMsgs[errorCode];
}
response.sendRedirect(request.getParameter("returnTo")+"?code="+errorCode+"&msg="+errorMsg);
%>
<br>