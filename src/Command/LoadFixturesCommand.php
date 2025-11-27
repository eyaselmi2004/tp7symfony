<?php

namespace App\Command;

use App\Entity\Article;
use App\Entity\Category;
use Doctrine\ORM\EntityManagerInterface;
use Symfony\Component\Console\Attribute\AsCommand;
use Symfony\Component\Console\Command\Command;
use Symfony\Component\Console\Input\InputInterface;
use Symfony\Component\Console\Output\OutputInterface;
use Symfony\Component\Console\Style\SymfonyStyle;

#[AsCommand(
    name: 'app:load-fixtures',
    description: 'Load sample data (categories and articles) into the database'
)]
class LoadFixturesCommand extends Command
{
    public function __construct(
        private EntityManagerInterface $entityManager
    ) {
        parent::__construct();
    }

    protected function execute(InputInterface $input, OutputInterface $output): int
    {
        $io = new SymfonyStyle($input, $output);

        $io->title('Loading fixtures...');

        // Clear existing data (optional - comment out if you want to keep existing data)
        $this->entityManager->createQuery('DELETE FROM App\Entity\Article')->execute();
        $this->entityManager->createQuery('DELETE FROM App\Entity\Category')->execute();

        // Create Categories
        $categories = [];
        
        $category1 = new Category();
        $category1->setTitre('Électronique');
        $category1->setDescription('Appareils électroniques et gadgets');
        $this->entityManager->persist($category1);
        $categories[] = $category1;

        $category2 = new Category();
        $category2->setTitre('Vêtements');
        $category2->setDescription('Vêtements et accessoires de mode');
        $this->entityManager->persist($category2);
        $categories[] = $category2;

        $category3 = new Category();
        $category3->setTitre('Maison & Jardin');
        $category3->setDescription('Articles pour la maison et le jardin');
        $this->entityManager->persist($category3);
        $categories[] = $category3;

        $category4 = new Category();
        $category4->setTitre('Sport');
        $category4->setDescription('Équipements et accessoires de sport');
        $this->entityManager->persist($category4);
        $categories[] = $category4;

        $this->entityManager->flush();
        $io->success(sprintf('Created %d categories', count($categories)));

        // Create Articles
        $articles = [
            ['nom' => 'Smartphone iPhone 15', 'prix' => 999, 'category' => $categories[0]],
            ['nom' => 'Ordinateur Portable Dell', 'prix' => 1299, 'category' => $categories[0]],
            ['nom' => 'Écouteurs Sans Fil', 'prix' => 199, 'category' => $categories[0]],
            ['nom' => 'Tablette Samsung', 'prix' => 599, 'category' => $categories[0]],
            ['nom' => 'T-Shirt Coton Bio', 'prix' => 29, 'category' => $categories[1]],
            ['nom' => 'Jean Slim Fit', 'prix' => 79, 'category' => $categories[1]],
            ['nom' => 'Veste en Cuir', 'prix' => 299, 'category' => $categories[1]],
            ['nom' => 'Chaussures de Sport', 'prix' => 129, 'category' => $categories[1]],
            ['nom' => 'Canapé 3 Places', 'prix' => 899, 'category' => $categories[2]],
            ['nom' => 'Table Basse Moderne', 'prix' => 249, 'category' => $categories[2]],
            ['nom' => 'Lampadaire Design', 'prix' => 149, 'category' => $categories[2]],
            ['nom' => 'Plante Décorative', 'prix' => 39, 'category' => $categories[2]],
            ['nom' => 'Vélo de Course', 'prix' => 799, 'category' => $categories[3]],
            ['nom' => 'Haltères Ajustables', 'prix' => 199, 'category' => $categories[3]],
            ['nom' => 'Tapis de Yoga', 'prix' => 49, 'category' => $categories[3]],
            ['nom' => 'Raquette de Tennis', 'prix' => 129, 'category' => $categories[3]],
        ];

        foreach ($articles as $articleData) {
            $article = new Article();
            $article->setNom($articleData['nom']);
            $article->setPrix((string)$articleData['prix']);
            $article->setCategory($articleData['category']);
            $this->entityManager->persist($article);
        }

        $this->entityManager->flush();
        $io->success(sprintf('Created %d articles', count($articles)));

        $io->success('Fixtures loaded successfully!');

        return Command::SUCCESS;
    }
}

