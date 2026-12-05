package com.szs.warehouse.entities;

import jakarta.persistence.*;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Size;
import jakarta.validation.constraints.Pattern;

import lombok.AllArgsConstructor;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;
import lombok.AccessLevel;

import org.hibernate.Hibernate;


/*
 * @NoArgsConstructor generuje konstruktor domyślny,
 * natomiast @AllArgsConstructor tworzy konstruktor parametryczny
 * dla wszystkich pól klasy. Te konstruktory są wymagane. Jedyne czego
 * brakuje to konstruktora parametrycznego ale bez podawania id.
 * Jak tworzymy nowego dostawcę to nie obchodzi nas id - mamy świadomość
 * że baza za nas ustawi odpowiednie id dla nowego dostawcy.
 * Z tego właśnie powodu tworzymy ten konstruktor.
 * 
 * @Getter oraz @Setter generuje Gettery i settery dla wszystkich pól.
 * 
 */

@Entity
@Table(name = "dostawcy")
@NoArgsConstructor
@AllArgsConstructor
@Getter
@Setter
public class Dostawca 
{

	public Dostawca(String nazwa, String nip, String adres, String telefon, String email)
	{
		this.nazwa   = nazwa;
		this.nip     = nip;
		this.adres   = adres;
		this.telefon = telefon;
		this.email   = email;
	}
	
    @Override
    public boolean equals(Object o)
    {
        if (this == o) return true;
        
        if (o == null || Hibernate.getClass(this) != Hibernate.getClass(o)) 
        	return false;
        
        Dostawca other = (Dostawca) o;
        
        return id != null && id.equals(other.getId());
    }

    @Override
    public int hashCode()
    {
        return getClass().hashCode();
    }
    
	
	/*
	 * @Id flaguje pole jako id.
	 * 
	 * W @Column podajemy nazwę kolumny do której się
	 * odnosimy. 
	 * 
	 * Walidacja @NotBlank dotyczy NOT NULL. 
	 * Czyli jeżeli ktoś wprowadzi pusty String
	 * no to system zwraca message.
	 * 
	 * Walidacja @Size odnosi się do rozmiarów Stringa.
	 * Wpisujemy tyle ile wpisane jest w VARCHAR.
	 * Jezeli user przekroczy wartość max no to zwracany jest
	 * message.
	 * 
	 * W @Pattern ustawiamy regexp czyli kopiujemy gotowego regexa z
	 * bazy pomijając ^ na początku oraz $ na końcu.
	 * Jeżeli wprowadzona wartość nie spełnia patternu to zwracane jest
	 * message.
	 * 
	 * flags = Pattern.Flag.CASE_INSENSITIVE
	 * Mówi walidatorowi, żeby przy sprawdzaniu regexu nie rozróżniał wielkich i małych liter.
	 * 
	 * @Setter(AccessLevel.NONE) nad konkretnym polem to wyjątek, który mówi: 
	 * dla tego pola settera nie generuj.
	 */
    
    
	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "id_dostawcy")
	@Setter(AccessLevel.NONE)
	private Integer id;
	
	@NotBlank(message = "Nazwa jest obowiązkowa")
	@Size(max = 150, message = "Nazwa nie może przekaczać 150 znaków")
	@Column(name = "nazwa", nullable = false, length = 150)
	private String nazwa;

	
	@Pattern(regexp = "[0-9]{10}", message = "NIP musi składać się z 10 cyfr")
	@Column(name = "nip", unique = true, length = 10)
	private String nip;
	
	
	@Size(max = 200, message = "Adres nie może przekraczać 200 znaków")
	@Column(name = "adres", length = 200)
	private String adres;
	
	
	@Pattern(regexp = "\\+?[0-9 ()-]{7,20}", message = "Nieprawidłowy numer telefonu")
	@Size(max = 20, message = "Telefon może mieć maksymalnie 20 znaków")
	@Column(name = "telefon", length = 20)
	private String telefon;
	
	
	@Size(max = 120, message = "Email może mieć maksymalnie 120 znaków")
	@Pattern
	(
	    regexp = "[A-Z0-9._%+-]+@[A-Z0-9.-]+\\.[A-Z]{2,}",
	    flags = Pattern.Flag.CASE_INSENSITIVE,
	    message = "Nieprawidłowy adres email"
	)
	@Column(name = "email", length = 120)
	private String email;
	
	

	
}
