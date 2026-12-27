package com.devondeck.api.reference;

import java.util.ArrayList;
import java.util.LinkedHashSet;
import java.util.List;
import java.util.Locale;
import java.util.Set;
import org.springframework.stereotype.Service;

@Service
public class ReferenceOptionsService {

    private static final List<String> PROFESSIONAL_TITLES = List.of(
            "Développeur Full Stack",
            "Développeur Front-End",
            "Développeur Back-End",
            "Développeur Web",
            "Développeur Mobile",
            "Développeur d’applications",
            "Développeur logiciel",
            "Développeur de jeux vidéo",
            "Développeur systèmes embarqués",
            "Développeur blockchain",
            "Développeur IA",
            "Développeur Data",
            "Ingénieur logiciel"
    );

    private static final List<String> ORGANISATION_SECTORS = List.of(
            "Informatique et technologies",
            "Développement logiciel",
            "Intelligence artificielle",
            "Business Intelligence (BI)",
            "Data et analytics",
            "Finance et banque",
            "FinTech",
            "Cybersécurité",
            "Télécommunications",
            "Conseil et services IT",
            "Commerce et e-commerce",
            "Santé",
            "Industrie",
            "Éducation",
            "Autre"
    );

    private static final List<String> TUNISIAN_CITIES = List.of(
            "Ariana",
            "Béja",
            "Ben Arous",
            "Bizerte",
            "Gabès",
            "Gafsa",
            "Hammamet",
            "Jendouba",
            "Kairouan",
            "Kasserine",
            "Kébili",
            "Le Kef",
            "Mahdia",
            "Manouba",
            "Médenine",
            "Monastir",
            "Nabeul",
            "Sfax",
            "Sidi Bouzid",
            "Siliana",
            "Sousse",
            "Tataouine",
            "Tozeur",
            "Tunis",
            "Zaghouan"
    );

    private static final List<String> LANGUAGES = List.of(
            "ABAP",
            "Apex",
            "Assembly",
            "Bash",
            "C",
            "C#",
            "C++",
            "Clojure",
            "COBOL",
            "DAX",
            "Dart",
            "Elixir",
            "Erlang",
            "F#",
            "Fortran",
            "Go",
            "Groovy",
            "Haskell",
            "Java",
            "JavaScript",
            "Julia",
            "Kotlin",
            "Lua",
            "MATLAB",
            "MySQL",
            "Objective-C",
            "OCaml",
            "Perl",
            "PHP",
            "PL/SQL",
            "PowerShell",
            "Python",
            "R",
            "Ruby",
            "Rust",
            "Scala",
            "Shell",
            "Solidity",
            "SQL",
            "Swift",
            "T-SQL",
            "TypeScript",
            "VB.NET",
            "Zig"
    );

    private static final List<String> FRAMEWORKS = List.of(
            ".NET",
            "AdonisJS",
            "Angular",
            "ASP.NET Core",
            "Astro",
            "Blazor",
            "CakePHP",
            "CodeIgniter",
            "Django",
            "Echo",
            "Electron",
            "Expo",
            "Express",
            "FastAPI",
            "Fastify",
            "Fiber",
            "Flask",
            "Flutter",
            "Gatsby",
            "Gin",
            "Hono",
            "Ionic",
            "Jakarta EE",
            "Koa",
            "Laravel",
            "Micronaut",
            "NestJS",
            "Next.js",
            "Node.js",
            "Nuxt.js",
            "Phoenix",
            "Play Framework",
            "Quarkus",
            "React",
            "React Native",
            "Remix",
            "Ruby on Rails",
            "Sinatra",
            "SolidJS",
            "Spring Boot",
            "Spring MVC",
            "Svelte",
            "SvelteKit",
            "Symfony",
            "Tauri",
            "Vue.js"
    );

    private static final List<String> LIBRARIES = List.of(
            "Ant Design",
            "Apollo Client",
            "Axios",
            "Bootstrap",
            "Chakra UI",
            "Chart.js",
            "Cypress",
            "D3.js",
            "Date-fns",
            "Day.js",
            "ECharts",
            "Framer Motion",
            "GraphQL",
            "Hibernate",
            "i18next",
            "Jest",
            "Joi",
            "JPA",
            "JUnit",
            "Keras",
            "Leaflet",
            "Lodash",
            "Material UI (MUI)",
            "Matplotlib",
            "MobX",
            "Mockito",
            "Mongoose",
            "NgRx",
            "NumPy",
            "OpenCV",
            "Pandas",
            "Pinia",
            "Playwright",
            "Prisma",
            "PyTorch",
            "React Router",
            "Recharts",
            "Redux",
            "Redux Toolkit",
            "RxJS",
            "Scikit-learn",
            "Sequelize",
            "shadcn/ui",
            "Socket.io",
            "SQLAlchemy",
            "Styled Components",
            "SWR",
            "Tailwind CSS",
            "TanStack Query",
            "TensorFlow",
            "Three.js",
            "TypeORM",
            "Vitest",
            "Vuex",
            "Yup",
            "Zod",
            "Zustand"
    );

    private static final List<String> OTHER_OFFER_SKILLS = List.of(
            "HTML",
            "CSS",
            "PostgreSQL",
            "MongoDB",
            "Docker",
            "Kubernetes",
            "Git",
            "AWS",
            "Azure",
            "Figma"
    );

    private static final ReferenceOptionsResponse OPTIONS = new ReferenceOptionsResponse(
            PROFESSIONAL_TITLES,
            ORGANISATION_SECTORS,
            TUNISIAN_CITIES,
            LANGUAGES,
            FRAMEWORKS,
            LIBRARIES,
            buildOfferSkillSuggestions()
    );

    public ReferenceOptionsResponse getOptions() {
        return OPTIONS;
    }

    private static List<String> buildOfferSkillSuggestions() {
        Set<String> seen = new LinkedHashSet<>();
        List<String> result = new ArrayList<>();
        for (List<String> source : List.of(LANGUAGES, FRAMEWORKS, LIBRARIES, OTHER_OFFER_SKILLS)) {
            for (String item : source) {
                if (seen.add(item.toLowerCase(Locale.ROOT))) {
                    result.add(item);
                }
            }
        }
        return List.copyOf(result);
    }
}
