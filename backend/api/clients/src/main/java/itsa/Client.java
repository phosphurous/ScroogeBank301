package itsa;

import java.util.ArrayList;
import java.util.Date;
import java.util.List;

import com.fasterxml.jackson.annotation.JsonManagedReference;
import jakarta.persistence.*;
import jakarta.validation.constraints.*;

@Entity
public class Client {
	@Id
	private String clientId;

	@NotNull(message = "firstName is required")
	@NotBlank(message = "firstName is required")
	@Size(min = 2, max = 50, message = "firstName must be between 2 and 50 characters.")
	private String firstName;

	@NotNull(message = "lastName is required")
	@NotBlank(message = "lastName is required")
	@Size(min = 2, max = 50, message = "lastName must be between 2 and 50 characters.")
	private String lastName;

	@NotNull(message = "dob is required")
	private Date dob;

	@NotNull(message = "gender is required")
	@NotBlank(message = "gender is required")
	@Pattern(
        regexp = "^(Male|Female|Non-binary|Prefer not to say)$",
        message = "Gender must be one of the valid options: Male, Female, Non-binary, Prefer not to say."
    )
	private String gender;

	@NotBlank(message = "email is required.")
	@Email(message = "Please provide a valid email address.")
	private String email;

	@NotNull(message = "countryCode is required")
	@NotBlank(message = "countryCode is required")
	private String countryCode;

	@NotNull(message = "phoneNo is required")
	@NotBlank(message = "phoneNo is required")
	private String phoneNo;

	@NotNull(message = "address is required")
	@NotBlank(message = "address is required")
	@Size(min = 5, max = 100, message = "address must be between 5 and 100 characters.")
	private String address;

	@NotNull(message = "city is required")
	@NotBlank(message = "city is required")
	@Size(min = 2, max = 50, message = "city must be between 2 and 50 characters.")
	private String city;

	@NotNull(message = "state is required")
	@NotBlank(message = "state is required")
	@Size(min = 2, max = 50, message = "state must be between 2 and 50 characters.")
	private String state;

	@NotNull(message = "country is required")
	@NotBlank(message = "country is required")
	@Size(min = 2, max = 50, message = "country must be between 2 and 50 characters.")
	private String country;

	@NotNull(message = "postalCode is required")
	@NotBlank(message = "postalCode is required")
	@Size(min = 4, max = 10, message = "postalCode must be between 4 and 10 characters.")
	private String postalCode;

	@OneToMany(mappedBy = "client", cascade = CascadeType.ALL, orphanRemoval = true)
	@JsonManagedReference
	private List<Account> accounts = new ArrayList<>();

	private String createdByUserId;  // authenticated user Id from security
	
	public Client() { }

	public Client(String clientId, String firstName, String lastName, Date dob, String gender, String email,
			String countryCode, String phoneNo, String address, String city, String state, String country, String postalCode) {
		this.clientId = clientId;
		this.firstName = firstName;
		this.lastName = lastName;
		this.dob = dob;
		this.gender = gender;
		this.email = email;
		this.countryCode = countryCode;
		this.phoneNo = phoneNo;
		this.address = address;
		this.city = city;
		this.state = state;
		this.country = country;
		this.postalCode = postalCode;
	}

	public String getClientId() {
		return clientId;
	}

	public void setClientId(String clientId) {
		this.clientId = clientId;
	}

	public String getFirstName() {
		return firstName;
	}

	public void setFirstName(String firstName) {
		this.firstName = firstName;
	}

	public String getLastName() {
		return lastName;
	}

	public void setLastName(String lastName) {
		this.lastName = lastName;
	}

	public Date getDob() {
		return dob;
	}

	public void setDob(Date dob) {
		this.dob = dob;
	}

	public String getGender() {
		return gender;
	}

	public void setGender(String gender) {
		this.gender = gender;
	}

	public String getEmail() {
		return email;
	}

	public void setEmail(String email) {
		this.email = email;
	}

	public String getPhoneNo() {
		return phoneNo;
	}

	public void setPhoneNo(String phoneNo) {
		this.phoneNo = phoneNo;
	}

	public String getCountryCode() {
		return countryCode;
	}

	public void setCountryCode(String countryCode) {
		this.countryCode = countryCode;
	}

	public String getAddress() {
		return address;
	}

	public void setAddress(String address) {
		this.address = address;
	}

	public String getCity() {
		return city;
	}

	public void setCity(String city) {
		this.city = city;
	}

	public String getState() {
		return state;
	}

	public void setState(String state) {
		this.state = state;
	}

	public String getCountry() {
		return country;
	}

	public void setCountry(String country) {
		this.country = country;
	}

	public String getPostalCode() {
		return postalCode;
	}

	public void setPostalCode(String postalCode) {
		this.postalCode = postalCode;
	}

	public List<Account> getAccounts() {
		return accounts;
	}

	public void setAccounts(List<Account> accounts) {
		this.accounts = accounts;
	}

	public void addAccount(Account account) {
		account.setClient(this);
		this.accounts.add(account);
	}

	public void removeAccount(Account account) {
		account.setClient(null);
		this.accounts.remove(account);
	}

	public String getCreatedByUserId() {
		return createdByUserId;
	}

	public void setCreatedByUserId(String createdByUserId) {
		this.createdByUserId = createdByUserId;
	}

	@Override
	public String toString() {
		return "Client{" +
				"clientId='" + clientId + '\'' +
				", firstName='" + firstName + '\'' +
				", lastName='" + lastName + '\'' +
				", dob=" + dob +
				", gender='" + gender + '\'' +
				", email='" + email + '\'' +
				", countryCode='" + countryCode + '\'' +
				", phoneNo='" + phoneNo + '\'' +
				", address='" + address + '\'' +
				", city='" + city + '\'' +
				", state='" + state + '\'' +
				", country='" + country + '\'' +
				", postalCode='" + postalCode + '\'' +
				", accounts=" + accounts.size() + " account(s)" +
				'}';
	}
}
